local mp_gamemode = Convars.GetStr("mp_gamemode").tolower();
if(mp_gamemode == "survival" || mp_gamemode == "versus" || mp_gamemode == "scavenge" || mp_gamemode == "mutation15"){
	error("'Restore Checkpoint' failed to load. This add-on does not work in "+ mp_gamemode +" game mode.");
	return;
}

const version = "2026-04-11";

printl(format("<ADDON> Restore Checkpoint System loaded. v%s", version));

IncludeScript("restore_checkpoint/raya_timer");
IncludeScript("restore_checkpoint/lang_print");
IncludeScript("restore_checkpoint/introskip");


::rs_cp<-{
	/*
	*	SaveTableに null を使ってはいけない。
	*	
	*	↓入ってはいけないもの
	*	entityそのまま
	*	Vectorそのまま
	*	GetScriptScope()
	*	function
	*	instance
	*	null
	*/
	// 一度RestoreTableしたら保存データは消える。 連続でRestoreTableできないため、SaveTableで閉じる必要がある。
	
	/*
		【ロジック説明】
		
		thinkIntervalの間隔でセーブ処理が行われる。
		設定問わずパニックイベント中・フィナーレ開始後・ラウンド終了後はセーブ処理は行われない。
		
		
		人間プレイヤーの中から getSurvFlowTypeに沿った生存者が選ばれる。
		人間プレイヤーがいなければBotの中から選ばれる。
		以下の生存者は対象外。
		・スタック中の生存者
		・不正なナビゲーションにいる生存者
		・はしごに登っている生存者
		・ダウン中の生存者(任意)
		・特殊感染者に拘束されている生存者(任意)
		
		
		選ばれた生存者のFlowが前回セーブしたFlowより stockFlow以上高ければ、「その生存者の位置とFlow、各生存者のHP・インベントリ」のデータをセーブしてストックを溜める。
		死亡やダウンしていた生存者のHP・インベントリはセーブされない。 restoreHPがtrueの場合、死亡やダウンしていた生存者のHPは、Revive後と同じHP(仮体力30) となる。
		
		全滅時にloadIntervalFlow間隔で更新された最新のロードポイントが復元される。
		全滅時にパニックイベント中なら、最新のロードポイントのFlowから hordeBehindFlow%以上手前のストックから復元される。
		
		パニックイベント・クレッシェンドイベントを確実に判定する方法が不明なため、CIの挙動で判定していて、CIがいないマップだと判定ができない。
	*/
	
	thinkInterval = 5.0				// [0.1 ~ 60.0] データのセーブ処理を行うタイマーの間隔。 小さくするとセーブミスを減らせるが、環境によっては処理が重くなる。
	loadIntervalFlow = 20				// [1 ~ 99] データをロードする進行度の間隔。 指定値が20の場合、Flowが20%以上進むたびにロードポイントが更新され、常に最新のものが復元に使われる。
	stockFlow = 5					// [1 ~ 20] データのストックをするFlowの間隔。 指定値が小さいとこまめにセーブされるが、データ数が大きくなる。
	hordeBehindFlow = 5				// [-1 | 1 ~ 50] ホード中に全滅した場合、現在のFlowから指定値以上後ろのFlowから復元する。 すぐにはホード判定を返せないため、パニックイベント中にセーブされてしまった場合、復元先がゲートが開いたあと等で詰む可能性がある。 -1で無効。
	disablePanicDelay = 15.0			// [0.1 ~ 60.0] ゾンビのラッシュが落ち着いたと判断されてから、パニックイベント判定を切るまでの秒数。 実際にパニックイベント中でもゾンビの落ち着きがあるため、すぐに判定を切ると、パニックイベント中にセーブされてしまう。
	getSurvFlowType = 1				// [1 | 2] 選ばれる生存者の対象。 1=最も高いFlowの生存者、2=最も低いFlowの生存者。
	exclude_IncapSurv = false			// [true | false] trueの場合、ダウン中の生存者は選ばない。
	exclude_DominatedSurv = false		// [true | false] trueの場合、特殊感染者に拘束されている生存者は選ばない。
	noSave_DuringTankInPlay = true	// [true | false] trueの場合、Tankと戦闘中の間はセーブされない。
	noSave_AfterFlow = -1				// [-1 | 50 ~ 100] 指定値のFlow以降ではセーブしない(セーブ処理タイマーを切る)。
	restoreTiming = 1				// [1 | 2] 復元を行うタイミング。 1=ラウンド開始時すぐ、2=セーフルームを出たら(アドオンマップだとセーフルームにいてもセーフルームを出た判定になることがある)。
	saveAnnounce = 2					// [0 ~ 2] loadIntervalFlowの値%でセーブされたときに通知するかどうか。 0=無効、1=プリントのみ、2=プリントとサウンド。
	sndName_Notice = "EDIT_PLACE_PICK"	// ["string"] saveAnnounceが2の場合、通知時のサウンドスクリプト。
	prohibitBehindTime = 120			// [-1 | 1 ~ 1800] 復元が成功したあと、指定値の秒数が経つまで、Tankと戦闘中に後ろにゾンビがスポーンすることを禁止する。 後方に湧いたCIで退路が塞がるのを防ぐため。 -1で無効。
	fadeOut_Restore = true			// [true | false] trueの場合、復元時に黒画面でフェードする。 マップ側でフェードアウト処理がある場合は効かない。
	sndName_Restore = "Event.LargeAreaRevealed" // ["string"] 復元時のサウンドスクリプト。 空白の場合、音を鳴らさない。
	giveWepapon_AtLeast = 2			// [0 ~ 2] 復元が成功したあと、インベントリがカラの場合、最低でも渡す武器。 0=何も渡さない(非推奨)、1=ハンドガンのみ、2=ハンドガンとTier1武器。
	giveAmmo_Multiply = 1.0			// [-1 | 0.0 ~ 1.0] プライマリ武器の弾薬数を、指定値の倍数にセットする。 -1でセットしない。
	restoreHP = true					// [true | false] trueの場合、HPを復元する。falseの場合、ラウンド開始直後のHPのまま。
	restoreHP_AtLeast = 80			// [-1 | 2 ~ 100] 復元時にHPが指定値未満の場合、HPを指定値にセットする。 -1で無効。
	restoreHP_Type = 0				// [0 ~ 3] 指定値にセットするHPのパターン。 restoreHP_AtLeastが2以上で有効。 0=実体力で埋め合わせる、 1=仮体力で埋め合わせる、 2=実体力が不足していれば、実体力を足し、仮体力はそのまま残す、 3=実体力が不足していれば、実体力を足し、余った分だけ仮体力を残す。
	
	debug = false					// [true | false] trueの場合、処理内容をサーバーのホストにのみ通知する。
	
	g_NextSurvivorUID = 1
	s_MapName = ""
	isInitiate = false
	initialPos = Vector(0,0,0)
	prohibitBehindStamp = 0
	isRestoreDisabled = false
	isRoundEnd = false
	isFinaleStart = false
	isPanicEvent = 0.0
	isForceStopSave = false
	lastFlow = 0
	trulySaveFlow = 0
	dir_setting = "kirin weapon/restore_checkpoint_system/rscp_settings.txt"
	dir_log = "kirin weapon/restore_checkpoint_system/logs.txt"
	
	commonList = []
	survivorsList = []
	
	lastRestoreLibraryBucket = -1
	
	settingsLoadWarnings = []

	function OnGameEvent_round_start_post_nav(params)
	{
		// まだメモリに残っているときがあるので、マップを一番最初に始めたときに初期化
		if(Director.GetMissionWipes() == 0){
			SaveTable("rs_table", {});
			SaveTable("rs_common", {});
			SaveTable("rs_survivors", {});
			SaveTable("rs_history", {});
		}
		
		::rs_cp.save_ems_settings();
		::rs_cp.load_ems_settings();
		
		::rs_cp.s_MapName = Director.GetMapName().tolower();
	}
	function OnGameEvent_player_spawn(params)
	{
		if(::rs_cp.isInitiate)
			return;
		
		local player = GetPlayerFromUserID(params.userid);
		if(player.GetZombieType() != 9)
			return;
		
		::rs_cp.isInitiate = true;
		::rs_cp.initialPos = player.GetOrigin();
		
		if(::rs_cp.restoreTiming != 2)
			::rs_cp.tryRestoreCheckpoint();
	}
	
	function getRestoreLibraryBucket(flow)
	{
		// stockFlow 単位に丸める。 例: stockFlow=5 のとき 37.4 -> 35, 21.2 -> 20
		if(flow < 0) return -1;
		return floor(flow.tofloat() / ::rs_cp.stockFlow) * ::rs_cp.stockFlow;
	}
	// Kirin Menu manual checkpoint bridge.
	// Returns the restore-library bucket on success, or a negative status code:
	// -10 round/finale ended, -11 map blocked, -12 Tank active,
	// -13 horde/panic active, -14 no valid survivor/flow, -15 unsafe map flow.
	function manualSaveCheckpoint()
	{
		if(::rs_cp.isRoundEnd || ::rs_cp.isFinaleStart)
			return -10;
		if(::rs_cp.isForceStopSave)
			return -11;
		if(::rs_cp.noSave_DuringTankInPlay && Director.IsTankInPlay())
			return -12;
		if(::rs_cp.isHordeNow() || ::rs_cp.isPanicEvent > 0.0)
			return -13;

		local standSurvData = ::rs_cp.getSurvivorStandFlow();
		local owner = standSurvData[0];
		local stand_pos = standSurvData[1];
		local stand_flow = standSurvData[2];
		if(owner == null || stand_flow < 0)
			return -14;

		// Keep the same hard-stop safety used by the automatic save thinker.
		if((::rs_cp.s_MapName == "c1m4_atrium" && stand_flow >= 67)
			|| (::rs_cp.s_MapName == "c6m3_port" && stand_flow >= 85)
			|| (::rs_cp.s_MapName == "c11m4_terminal" && stand_flow >= 68)
			|| (::rs_cp.s_MapName == "c13m2_southpinestream" && stand_flow >= 76)
			|| (::rs_cp.s_MapName == "c13m3_memorialbridge" && stand_flow >= 80))
			return -15;
		if(::rs_cp.noSave_AfterFlow >= 1 && stand_flow >= ::rs_cp.noSave_AfterFlow)
			return -15;

		local common = {
			origin_x = stand_pos.x,
			origin_y = stand_pos.y,
			origin_z = stand_pos.z,
			flow = stand_flow
		};

		local survivors = [];
		for(local surv; surv = Entities.FindByClassname(surv, "player"); ){
			if(!surv.IsValid() || surv.GetZombieType() != 9)
				continue;

			local uid = ::rs_cp.EnsureSurvivorUID(surv);
			if(uid == null)
				continue;

			local row = {};
			row["uid"] <- uid;
			row["HP"] <- surv.GetHealth();
			row["HP_buff"] <- surv.GetHealthBuffer();
			row["isActive"] <- (!surv.IsIncapacitated() && !surv.IsDead() && !surv.IsDying() && !surv.IsHangingFromLedge());
			if(row["isActive"]){
				local angles = surv.EyeAngles();
				row["angles_x"] <- angles.x.tofloat();
				row["angles_y"] <- angles.y.tofloat();
				row["angles_z"] <- angles.z.tofloat();
			}
			row["invdata"] <- ::rs_cp.GetPlayerAllInventory(surv);
			survivors.append(row);
		}

		// Keep current-round stock arrays in sync with the normal backend.
		::rs_cp.commonList.append(common);
		::rs_cp.survivorsList.append(survivors);
		::rs_cp.lastFlow = stand_flow;
		::rs_cp.trulySaveFlow = stand_flow;

		local bucket = ::rs_cp.getRestoreLibraryBucket(stand_flow);
		local history_raw = {};
		RestoreTable("rs_history", history_raw);
		local history = {};
		history.list <- [];
		local replaced = false;

		if("list" in history_raw){
			foreach(entry in history_raw.list){
				if(("bucketFlow" in entry) && entry.bucketFlow == bucket){
					history.list.append({bucketFlow = bucket, common = common, survivors = survivors});
					replaced = true;
				}
				else{
					history.list.append(entry);
				}
			}
		}

		if(!replaced){
			local insert_index = history.list.len();
			foreach(i, entry in history.list){
				if(("bucketFlow" in entry) && bucket < entry.bucketFlow){
					insert_index = i;
					break;
				}
			}
			history.list.insert(insert_index, {bucketFlow = bucket, common = common, survivors = survivors});
		}
		SaveTable("rs_history", history);

		local playerName = IsPlayerABot(owner) ? owner.GetPlayerName()+" (Bot)" : owner.GetPlayerName();
		::rs_cp.debugPrint("\x04" + format("Manual checkpoint saved: (Position: %s) (%.1f%%)", playerName, stand_flow));
		if(::rs_cp.saveAnnounce >= 1){
			::rs_cp_print.printLang("checkpoint_saved");
			if(::rs_cp.saveAnnounce == 2)
				::rs_cp.emitAmbientSoundOnAll(::rs_cp.sndName_Notice);
		}

		return bucket;
	}

	function stockCurrentRoundToRestoreLibrary()
	{
		local history_raw = {};
		RestoreTable("rs_history", history_raw);

		local history = {};
		history.list <- [];

		// RestoreTable() 後の list は配列でないことがあるため、
		// いったん新しい配列へ詰め直してから使う
		if("list" in history_raw){
			foreach(entry in history_raw.list){
				history.list.append(entry);
			}
		}

		// 今ラウンドでストックした地点を、手動復元用ライブラリへ追加していく
		for(local i = 0; i < ::rs_cp.commonList.len(); i++){
			local value = ::rs_cp.commonList[i];
			if(value == null || !("flow" in value))
				continue;

			local bucket = ::rs_cp.getRestoreLibraryBucket(value.flow);
			local exists = false;
			
			// 同じ flow バケットは 1件だけ保持する。
			// 既に存在する場合は自動上書きしない
			foreach(entry in history.list){
				if(("bucketFlow" in entry) && entry.bucketFlow == bucket){
					exists = true;
					break;
				}
			}
			if(exists)
				continue;

			local get_list = [];
			if(::rs_cp.survivorsList.len() > 0){
				local surv_index = i;
				
				// commonList と survivorsList の要素数がズレても落ちないように補正
				if(surv_index >= ::rs_cp.survivorsList.len())
					surv_index = ::rs_cp.survivorsList.len() - 1;
				if(surv_index < 0)
					surv_index = 0;

				get_list = ::rs_cp.survivorsList[surv_index];
				if(get_list == null)
					get_list = [];
			}

			// list表示や previous の扱いを安定させるため、
			// bucketFlow 昇順になる位置へ挿入する
			local insert_index = history.list.len();
			foreach(j, entry in history.list){
				if(("bucketFlow" in entry) && bucket < entry.bucketFlow){
					insert_index = j;
					break;
				}
			}

			history.list.insert(insert_index, {
				bucketFlow = bucket,
				common = value,
				survivors = get_list
			});
		}

		SaveTable("rs_history", history);
	}
	function getRestoreLibraryList()
	{
		local history = {};
		RestoreTable("rs_history", history);
		if(!("list" in history))
			history.list <- [];
		
		// RestoreTable() すると保存データが消えるため、
		// 読み出したあと必ず SaveTable() で戻しておく
		local result = history.list;
		SaveTable("rs_history", history);
		return result;
	}
	function findRestoreLibraryBucketByFlow(flow)
	{
		local history = {};
		RestoreTable("rs_history", history);
		if(!("list" in history))
			history.list <- [];

		// 指定 flow 以下の中で、最も近い bucketFlow を探す
		// 例: 43 を指定したら 40 を返す
		local result = -1;
		foreach(entry in history.list){
			if(!("bucketFlow" in entry))
				continue;

			if(entry.bucketFlow <= flow && (result < 0 || entry.bucketFlow > result))
				result = entry.bucketFlow;
		}

		SaveTable("rs_history", history);
		return result;
	}
	function findPreviousRestoreLibraryBucket(base_bucket)
	{
		local history = {};
		RestoreTable("rs_history", history);
		if(!("list" in history))
			history.list <- [];

		// 現在の復元地点より前にある bucket の中で、
		// 最も近い 1つ前の bucketFlow を返す
		local result = -1;
		foreach(entry in history.list){
			if(!("bucketFlow" in entry))
				continue;

			if(entry.bucketFlow < base_bucket && (result < 0 || entry.bucketFlow > result))
				result = entry.bucketFlow;
		}

		SaveTable("rs_history", history);
		return result;
	}
	function restoreFromLibraryBucket(bucket)
	{
		local history = {};
		RestoreTable("rs_history", history);
		if(!("list" in history))
			history.list <- [];

		// 指定された bucketFlow に一致する復元データを探す
		local entry = null;
		foreach(value in history.list){
			if(("bucketFlow" in value) && value.bucketFlow == bucket){
				entry = value;
				break;
			}
		}

		SaveTable("rs_history", history);

		if(entry == null || !("common" in entry) || !("survivors" in entry))
			return false;

		// 手動復元でも既存の復元処理をそのまま使えるように、
		// 一度 rs_common / rs_survivors に詰め直してから restoreStockData() を呼ぶ
		SaveTable("rs_common", entry.common);
		SaveTable("rs_survivors", { list = entry.survivors });

		// previous コマンド用に、最後に復元した bucket を記録
		::rs_cp.lastRestoreLibraryBucket = bucket;
		return ::rs_cp.restoreStockData(entry.common, { list = entry.survivors });
	}
	
	function tryRestoreCheckpoint()
	{
		local gt_data = {};
		RestoreTable("rs_table", gt_data);
		if("gametime" in gt_data && Director.GetTotalElapsedMissionTime() > gt_data["gametime"])
		{
			if("restoreDisabled" in gt_data && gt_data["restoreDisabled"]){
				::rs_cp.isRestoreDisabled = true;
				::rs_cp_print.printLang("warning_stop_restore");
				SaveTable("rs_table", gt_data);
				return;
			}
			
			// チャプター開始直後のイントロ演出がある場合はスキップ
			if(Director.IsSessionStartMap())
				::rs_introFunc.introSkip();
			
			// 自動復元用として保存されている 1件の地点データを読む
			local data_common = {};	RestoreTable("rs_common", data_common);
			local data_surv = {};		RestoreTable("rs_survivors", data_surv);
			
			// 実際の復元処理本体は restoreStockData() にまとめている
			::rs_cp.restoreStockData(data_common, data_surv);
		}
	}
	function restoreStockData(data_common, data_surv)
	{
		if(data_surv != null && ("list" in data_surv) && data_common != null && data_common.len() > 0){
			::rs_cp.commonList = [];
			::rs_cp.survivorsList = [];
			
			// 復元した地点そのものを、今ラウンドの最初のストックとして持たせる
			::rs_cp.commonList.append(data_common);
			::rs_cp.survivorsList.append(data_surv.list);
			
			// lastFlow / trulySaveFlow を復元先に合わせ直し、それより前の地点を再ストックしないようにする
			::rs_cp.lastFlow = data_common["flow"];
			::rs_cp.trulySaveFlow = data_common["flow"];
			::rs_cp.lastRestoreLibraryBucket = ::rs_cp.getRestoreLibraryBucket(data_common["flow"]);
			
			// 復元先が初期地点に近すぎる場合は、実行しない
			local tp_pos = Vector(data_common["origin_x"], data_common["origin_y"], data_common["origin_z"]);
			if((tp_pos - ::rs_cp.initialPos).Length() > 500){
				local is_restore_success = false;
				
				for(local surv; surv = Entities.FindByClassname(surv, "player"); ){
					if(!surv.IsValid() || surv.GetZombieType() != 9)
						continue;
					
					if(!IsPlayerABot(surv)){
						if(::rs_cp.fadeOut_Restore) ::rs_cp.Effect_FadeScreen(surv, 0, 0, 0, 255, 1.0, 1.6, false, true);
						if(::rs_cp.sndName_Restore != "") EmitAmbientSoundOn(::rs_cp.sndName_Restore, 1.0, 350, 100, surv); //"Event.LargeAreaRevealed"
					}
					else
						CommandABot( { cmd = 3, bot = surv } );
					
					local is_matched = false;
					local SurvScope = surv.GetScriptScope();
					local scopeUID = ("SurvivorUID" in SurvScope) ? SurvScope.SurvivorUID : -1;
					foreach (row in data_surv.list){
						if(row.uid == scopeUID){
							surv.SetOrigin(tp_pos);
							::rs_cp.RestorePlayerAllInventory(surv, row.invdata);
							::raya_timer.AddTimer(0.5, true, retrySetOrigin, {surv = surv, tp_pos = tp_pos, thatTime = Time(), awayStartTime = null});
							
							NetProps.SetPropFloat(surv, "m_flLaggedMovementValue", 0.0);
							
							if(::rs_cp.restoreHP)
								::raya_timer.AddTimer(0.2, false, ::rs_cp.setHPTimer, {surv = surv, row = row});
							
							if(row["isActive"] && "angles_x" in row){
								surv.SnapEyeAngles(QAngle(row["angles_x"], row["angles_y"], row["angles_z"]));
							}
							
							is_matched = true;
							is_restore_success = true;
						}
					}
					
					if(!is_matched)
						::rs_cp.debugPrint(format("No UID matched %s's UID. (UID: %d)", surv.GetPlayerName(), scopeUID));
				}
				
				// 復元直後、Tank中はCIの後ろ湧きを防止
				if(is_restore_success && ::rs_cp.prohibitBehindTime > 0){
					::rs_cp.prohibitBehindStamp++;
					local stamp = ::rs_cp.prohibitBehindStamp;
					::rs_cp.markCurrentInfectedForProhibitBehind(stamp);

					::raya_timer.AddTimer(0.1, true, ::rs_cp.prohibitBehindInfectedTimer, { endTime = Time() + ::rs_cp.prohibitBehindTime, stamp = stamp });
				}
				
				return is_restore_success;
			}
			else
				::rs_cp.debugPrint(format("The distance between tp_pos and initialPos is too close. (dist: %.1f)", (tp_pos - ::rs_cp.initialPos).Length()));
		}
		else
			::rs_cp.debugPrint("The data received is corrupted or empty.");
		
		return false;
	}
	function retrySetOrigin(params){
		local surv = params.surv;
		if(surv == null || !surv.IsValid())
			return false;
		
		local time = Time();
		
		if((surv.GetOrigin() - ::rs_cp.initialPos).Length() > 500){
			if(params.awayStartTime == null){
				params.awayStartTime = time;
			}
			else if(time >= params.awayStartTime + 1.0){
				NetProps.SetPropFloat(surv, "m_flLaggedMovementValue", 1.0);
				
				if(time >= params.awayStartTime + 3.0)
					return false;
			}
		}
		else{
			params.awayStartTime = null;
			surv.SetOrigin(params.tp_pos);
			::rs_cp.debugPrint("\x04" + format("%s still in safe room. Trying to restore.", surv.GetPlayerName()));
			
			// 8秒経ったら復元失敗
			if(time >= params.thatTime + 12.0){
				NetProps.SetPropFloat(surv, "m_flLaggedMovementValue", 1.0);
				::rs_cp_print.printLang("failed_restore", {playerName = surv.GetPlayerName()});
				return false;
			}
		}
	}
	function setHPTimer(params){
		local surv = params.surv;
		local row = params.row;
		
		if(surv == null || !surv.IsValid())
			return;
		
		local hp = ("HP" in row) ? row["HP"] : surv.GetHealth();
		local hp_buff = ("HP_buff" in row) ? row["HP_buff"] : surv.GetHealthBuffer();

		if(row["isActive"]){
			surv.SetHealth(hp);
			surv.SetHealthBuffer(hp_buff);
		}
		else{
			hp = 1;
			hp_buff = 29.0;
			surv.SetHealth(hp);
			surv.SetHealthBuffer(hp_buff);
		}
		
		::rs_cp.debugPrint(format("%s: HP %d, tempHP %d", surv.GetPlayerName(), hp, hp_buff));

		if(::rs_cp.restoreHP_AtLeast >= 2){
			local total_hp = hp + hp_buff;

			switch(::rs_cp.restoreHP_Type){
				case 0: {
					if(total_hp < ::rs_cp.restoreHP_AtLeast){
						hp += (::rs_cp.restoreHP_AtLeast - total_hp);
						::rs_cp.debugPrint(format("%s's total HP was below %d. HP has been adjusted.", surv.GetPlayerName(), ::rs_cp.restoreHP_AtLeast));
					}
					break;
				}
				case 1: {
					if(total_hp < ::rs_cp.restoreHP_AtLeast){
						hp_buff += (::rs_cp.restoreHP_AtLeast - total_hp);
						::rs_cp.debugPrint(format("%s's total HP was below %d. temp HP has been adjusted.", surv.GetPlayerName(), ::rs_cp.restoreHP_AtLeast));
					}
					break;
				}
				case 2: {
					if(hp < ::rs_cp.restoreHP_AtLeast){
						hp += (::rs_cp.restoreHP_AtLeast - hp);
						::rs_cp.debugPrint(format("%s's real HP was below %d. HP has been adjusted.", surv.GetPlayerName(), ::rs_cp.restoreHP_AtLeast));
					}
					break;
				}
				case 3: {
					if(hp < ::rs_cp.restoreHP_AtLeast){
						hp_buff = total_hp - ::rs_cp.restoreHP_AtLeast;
						if(hp_buff < 0)
							hp_buff = 0.0;

						hp = ::rs_cp.restoreHP_AtLeast;
						::rs_cp.debugPrint(format("%s's real HP was below %d. HP has been adjusted and temp HP has been reduced.", surv.GetPlayerName(), ::rs_cp.restoreHP_AtLeast));
					}
					break;
				}
			}

			local max_hp = surv.GetMaxHealth();
			local new_total = hp + hp_buff;

			if(new_total > max_hp){
				hp_buff -= (new_total - max_hp);
				if(hp_buff < 0){
					hp += hp_buff;
					hp_buff = 0.0;
				}
			}

			if(hp < 1)		hp = 1;
			if(hp > max_hp)	hp = max_hp;
			
			surv.SetHealth(hp);
			surv.SetHealthBuffer(hp_buff);
		}
	}
	function markCurrentInfectedForProhibitBehind(stamp)
	{
		for(local infected; infected = Entities.FindByClassname(infected, "infected"); ){
			if(!infected.IsValid() || NetProps.GetPropInt(infected, "m_lifeState") != 0)
				continue;

			infected.ValidateScriptScope();
			infected.GetScriptScope().rs_cp_prohibitBehindStamp <- stamp;
		}
	}
	function prohibitBehindInfectedTimer(params)
	{
		if(Time() >= params.endTime)
			return false;
		
		local survMinFlow = null;
		for(local surv; surv = Entities.FindByClassname(surv, "player"); ){
			if(!surv.IsValid() || !surv.IsSurvivor() || surv.IsDead() || surv.IsDying())
				continue;

			local survFlow = GetCurrentFlowDistanceForPlayer(surv);
			if(survFlow < 0)
				continue;

			if(survMinFlow == null || survFlow < survMinFlow)
				survMinFlow = survFlow;
		}

		if(survMinFlow != null)
		{
			for(local infected; infected = Entities.FindByClassname(infected, "infected"); ){
				if(!infected.IsValid() || NetProps.GetPropInt(infected, "m_lifeState") != 0)
					continue;

				infected.ValidateScriptScope();
				local scope = infected.GetScriptScope();

				// 復元時点で既にいたCI、またはこのタイマー中に一度判定済みのCIは無視
				if(("rs_cp_prohibitBehindStamp" in scope) && scope.rs_cp_prohibitBehindStamp == params.stamp)
					continue;

				local infectedFlow = GetFlowDistanceForPosition(infected.GetOrigin());

				// 「この復元処理に対しては判定済み」として印を付ける
				scope.rs_cp_prohibitBehindStamp <- params.stamp;

				// 初回検出時の位置が、生存者最後尾より後ろならKill
				if(infectedFlow >= 0 && infectedFlow < survMinFlow && Director.IsTankInPlay()){
					//ClientPrint(null, 3, format("time: %.2f, survF: %.1f, infF: %.1f", Time(), survMinFlow, infectedFlow));
					infected.Kill();
				}
			}
		}
	}
	
	//function OnGameEvent_explain_panic_button(params){ ::rs_cp.event_params_check(params, "panic_button"); } //c8m2 ホード前✘ (create_panic_event発動)
	
	function OnGameEvent_finale_vehicle_incoming(params){ ::rs_cp.isRoundEnd = true; }
	function OnGameEvent_explain_gun_shop(params){ //start c1m2 gun_shop入ったら
		if(::rs_cp.s_MapName.find("c1m2_streets") != null){		::rs_cp.isForceStopSave = true; ::rs_cp.debugPrint("\x04" + "'isForceStopSave' set to true. gun_shop"); }
	}
	function OnGameEvent_explain_store_item_stop(params){ // end c1m2 コーラ届けたら
		if(::rs_cp.s_MapName.find("c1m2_streets") != null){		::rs_cp.isForceStopSave = false; ::rs_cp.debugPrint("\x04" + "'isForceStopSave' set to false. store_item_stop"); }
	}
	function OnGameEvent_explain_mall_alarm(params){ //start c1m3 end無し
		if(::rs_cp.s_MapName.find("c1m3_mall") != null){			::rs_cp.isPanicEvent = 60.0; ::rs_cp.debugPrint("\x04" + "Panic Event triggered. mall_alarm"); }
	}
	function OnGameEvent_explain_carousel_destination(params){ //start c2m2 end無し
		if(::rs_cp.s_MapName.find("c2m2_fairgrounds") != null){		::rs_cp.isPanicEvent = 30.0; ::rs_cp.debugPrint("\x04" + "Panic Event triggered. carousel_destination"); }
	}
	function OnGameEvent_explain_coaster_stop(params){ //start c2m3 end無し ゴールまでNoSave
		if(::rs_cp.s_MapName.find("c2m3_coaster") != null){		::rs_cp.isRoundEnd = true; ::rs_cp.debugPrint("\x04" + "Save Timer Force-Terminated. coaster_stop"); }
	}
	function OnGameEvent_explain_c2m4_ticketbooth(params){ //start c2m4 ホード前 ゴールまでNoSave
		if(::rs_cp.s_MapName.find("c2m4_barns") != null){			::rs_cp.isRoundEnd = true; ::rs_cp.debugPrint("\x04" + "Save Timer Force-Terminated. c2m4_ticketbooth"); }
	}
	function OnGameEvent_explain_perimeter(params){ //start c5m2
		if(::rs_cp.s_MapName.find("c5m2_park") != null){			::rs_cp.isPanicEvent = 60.0; ::rs_cp.debugPrint("\x04" + "Panic Event triggered. perimeter"); }
	}
	function OnGameEvent_explain_drawbridge(params){ //start c5m5 橋前 ゴールまでNoSave
		if(::rs_cp.s_MapName.find("c5m5_bridge") != null){			::rs_cp.isRoundEnd = true; ::rs_cp.debugPrint("\x04" + "Save Timer Force-Terminated. drawbridge"); }
	}
	function OnGameEvent_explain_mainstreet(params){ //start c10m4 ホード前 ゴールまでNoSave
		if(::rs_cp.s_MapName.find("c10m4_mainstreet") != null){		::rs_cp.isRoundEnd = true; ::rs_cp.debugPrint("\x04" + "Save Timer Force-Terminated. mainstreet"); }
	}
	function OnGameEvent_explain_train_lever(params){ //start c12m3 ホード前 ゴールまでNoSave
		if(::rs_cp.s_MapName.find("c12m3_bridge") != null){		::rs_cp.isRoundEnd = true; ::rs_cp.debugPrint("\x04" + "Save Timer Force-Terminated. train_lever"); }
	}
	
	function OnGameEvent_create_panic_event(params){
		if(::rs_cp.s_MapName == "c6m2_bedlam"){
			::rs_cp.isRoundEnd = true;
			::rs_cp.debugPrint("\x04" + "Save Timer Force-Terminated. c6m2_bedlam");
		} else {
			::rs_cp.isPanicEvent = 60.0;
			::rs_cp.debugPrint("\x04" + "create_panic_event executed.");
		}
	}
	//発動: c3m1(115s) c3m2(60s) c3m3(60s) c4m2(70s) c5m4(60s) c6m1 c6m2 c7m1 c7m2 c8m2 c8m3(20s) c8m4 c9m1 c10m2 c10m3 c11m2 c11m3 c12m2 c13m1 c13m3 c14m1
	
	
	function event_params_check(params, event_name){
		local msg = "Event: "+event_name;
		if("userid" in params){
			local player = GetPlayerFromUserID(params.userid);
			if(player != null && player.IsValid()) msg = format("%s, username %s", msg, player.GetPlayerName());
		}
		if("subject" in params){
			local ent = EntIndexToHScript(params["subject"]);
			msg = format("%s, subject %s", msg, ent.GetClassname());
		}
		
		::rs_cp.debugPrint(msg);
	}
	
	
	function OnGameEvent_map_transition(params){
		::rs_cp.isRoundEnd = true;
		
		SaveTable("rs_table", {});
		SaveTable("rs_common", {});
		SaveTable("rs_survivors", {});
		SaveTable("rs_history", {});
	}
	function OnGameEvent_mission_lost(params){
		::rs_cp.isRoundEnd = true;
		
		local gt_data = {};
		RestoreTable("rs_table", gt_data);
		gt_data["gametime"] <- Director.GetTotalElapsedMissionTime();
		SaveTable("rs_table", gt_data);
		::rs_cp.debugPrint(format("Total rounds gametime: %.1f", gt_data["gametime"]));
		
		::rs_cp.stockCurrentRoundToRestoreLibrary();
		
		if(::rs_cp.trulySaveFlow > 0 && ::rs_cp.commonList.len() > 0)
		{
			local index = ::rs_cp.commonList.len() - 1;
			foreach(i, value in ::rs_cp.commonList){
				if(value["flow"] >= ::rs_cp.trulySaveFlow){
					index = i;
					break;
				}
			}

			// パニックイベント中に全滅した場合は、 flow が ～%以上低い地点を探す
			if(::rs_cp.isPanicEvent > 0.0 || ::rs_cp.isHordeNow()){
				if(::rs_cp.hordeBehindFlow >= 1){
					local base_flow = ("flow" in ::rs_cp.commonList[index]) ? ::rs_cp.commonList[index].flow : ::rs_cp.trulySaveFlow;
	
					for(local i = ::rs_cp.commonList.len()-1; i >= 0; i--){
						local value = ::rs_cp.commonList[i];
						if(value["flow"] <= base_flow - ::rs_cp.hordeBehindFlow){
							index = i;
							break;
						}
					}
				}
			}

			// common 側の防御
			if(index < 0) index = 0;
			else if(index >= ::rs_cp.commonList.len())
				index = ::rs_cp.commonList.len() - 1;

			local save_data = ::rs_cp.commonList[ index ];
			SaveTable("rs_common", save_data);

			// survivors 側の防御:
			// common の index が無ければ最後の要素を使う
			local surv_index = index;
			if(::rs_cp.survivorsList.len() <= 0){
				SaveTable("rs_survivors", {});
				::rs_cp.debugPrint("survivorsList is empty.");
				return;
			}
			if(surv_index >= ::rs_cp.survivorsList.len())
				surv_index = ::rs_cp.survivorsList.len() - 1;
			if(surv_index < 0)
				surv_index = 0;

			local get_list = ::rs_cp.survivorsList[ surv_index ];
			if(get_list == null)
				get_list = [];

			SaveTable("rs_survivors", {list = get_list});
			
			if(!("restoreDisabled" in gt_data) || ("restoreDisabled" in gt_data && !gt_data["restoreDisabled"]))
				::rs_cp_print.printLang("restart_checkpoint");
		}
	}
	
	
	function OnGameEvent_player_left_safe_area(params){		
		if(::rs_cp.restoreTiming == 2)
			::rs_cp.tryRestoreCheckpoint();
		
		::rs_cp.debugPrint("\x04" + "Player left safe area, Starting save timer.");
		::raya_timer.AddTimer(5, false, ::rs_cp.saveSurvivorsDataTimerSet, {});
		
		if(::rs_cp.isRestoreDisabled)
			::rs_cp_print.printLang("disabled_notice");
		
		
		if(::rs_cp.settingsLoadWarnings.len() > 0){
			local host = GetListenServerHost();
			if(host != null && host.IsValid()){
				ClientPrint(host, 3, "\x05" + "[Restore Checkpoint System]");
				foreach(msg in ::rs_cp.settingsLoadWarnings)
					ClientPrint(host, 3, format("\x04[WARNING]\x01 %s", msg));

				::rs_cp.settingsLoadWarnings = [];
				
				EmitAmbientSoundOn("Instructor.ImportantLessonStart", 1.0, 550, 70, host);
			}
		}
	}
	function saveSurvivorsDataTimerSet(params)
	{
		local dummy = SpawnEntityFromTable("logic_script", {});
		dummy.ValidateScriptScope();
		dummy.GetScriptScope().saveSurvivorsDataThink <- function()
		{	
			if(::rs_cp.isRoundEnd || ::rs_cp.isFinaleStart){
				self.Kill();
				return 1;
			}
			
			if(::rs_cp.isForceStopSave){
				::rs_cp.debugPrint("\x04" + "No saving because 'isForceSaveStop' is true.");
				return ::rs_cp.thinkInterval;
			}
			
			if(::rs_cp.noSave_DuringTankInPlay && Director.IsTankInPlay()){
				::rs_cp.debugPrint("\x04" + "No saving during Tanks are active.");
				return ::rs_cp.thinkInterval;
			}
			
			local is_horde = ::rs_cp.isHordeNow();
			
			// パニックイベント中でも is_hordeがfalseになることがあるため、すぐにホード判定を切ってホード中にセーブされてしまわないように。
			if(is_horde){
				// create_panic_eventで設定した秒数は減らしていって、あとは disablePanicDelay で判定
				if(::rs_cp.isPanicEvent <= ::rs_cp.disablePanicDelay) ::rs_cp.isPanicEvent = ::rs_cp.disablePanicDelay;
				else ::rs_cp.isPanicEvent -= ::rs_cp.thinkInterval;
			}
			else
				::rs_cp.isPanicEvent -= ::rs_cp.thinkInterval;

			if(::rs_cp.isPanicEvent < 0.0)
				::rs_cp.isPanicEvent = 0.0;
			
			if(is_horde || ::rs_cp.isPanicEvent > 0.0){
				::rs_cp.debugPrint("\x04" + format("No saving during Panic Event. | left: %.1f", ::rs_cp.isPanicEvent));
				return ::rs_cp.thinkInterval;
			}
			
			local standSurvData = ::rs_cp.getSurvivorStandFlow();
			local owner = standSurvData[0];
			local stand_pos = standSurvData[1];
			local stand_flow = standSurvData[2];
			
			if(owner == null)	::rs_cp.debugPrint("Error: No candidates were found.");
			if(stand_flow <= -1)	::rs_cp.debugPrint("Error: Failed to get Flow.");
			
			// マップによって強制終了 (create_panic_eventが発動しないため)
			if( (::rs_cp.s_MapName == "c1m4_atrium" && stand_flow >= 67) //67%(3200) (エレベーター中でトリガー)
				|| (::rs_cp.s_MapName == "c6m3_port" && stand_flow >= 85) //85%(3700) (エレベーター中でトリガー)
				|| (::rs_cp.s_MapName == "c11m4_terminal" && stand_flow >= 68) //68%(12762) (ゲート前)
				|| (::rs_cp.s_MapName == "c13m2_southpinestream" && stand_flow >= 76) //76%(20246)
				|| (::rs_cp.s_MapName == "c13m3_memorialbridge" && stand_flow >= 80) //80%(19680)
			){ 
				::rs_cp.debugPrint("\x04" + "Save Timer Force-Terminated.");
				self.Kill();
				return 1;
			}
			// 指定値Flow以降 強制終了
			if(::rs_cp.noSave_AfterFlow >= 1 && stand_flow >= ::rs_cp.noSave_AfterFlow){
				::rs_cp.debugPrint("\x04" + "Save Timer Force-Terminated: Flow reached noSave_AfterFlow.");
				self.Kill();
				return 1;
			}
			
			if(owner != null && stand_flow >= ::rs_cp.lastFlow+::rs_cp.stockFlow) // stockFlow%ずつストック
			{
				local table = {};
				local restorePos = stand_pos;
				table["origin_x"] <- restorePos.x;
				table["origin_y"] <- restorePos.y;
				table["origin_z"] <- restorePos.z;
				table["flow"] <- stand_flow;
				::rs_cp.commonList.append(table); //ストックしていく
		
				local list = [];
				for(local surv; surv = Entities.FindByClassname(surv, "player"); ){
					if(!surv.IsValid() || surv.GetZombieType() != 9)
						continue;
					
					local uid = ::rs_cp.EnsureSurvivorUID(surv);
					if(uid == null)
						continue;
		
					local row = {};
					row["uid"] <- uid;
					row["HP"] <- surv.GetHealth();
					row["HP_buff"] <- surv.GetHealthBuffer();
					row["isActive"] <- (!surv.IsIncapacitated() && !surv.IsDead() && !surv.IsDying() && !surv.IsHangingFromLedge());
					if(row["isActive"]){
						local angles = surv.EyeAngles();
						row["angles_x"] <- angles.x.tofloat(); row["angles_y"] <- angles.y.tofloat(); row["angles_z"] <- angles.z.tofloat();
					}
					row["invdata"] <- ::rs_cp.GetPlayerAllInventory(surv);
					list.append(row);
				}
				::rs_cp.survivorsList.append(list); //ストックしていく
				
				/*
				common = [
					{origin_x = 0.0, },
					{},
					{}
				]
				
				survs = [
					[{uid = 0, inventory = ""}, {}, {}],
					[],
					[]
				]
				*/
				
				::rs_cp.lastFlow = stand_flow;
				
				local playerName = (IsPlayerABot(owner)) ? owner.GetPlayerName()+" (Bot)" : owner.GetPlayerName();
				::rs_cp.debugPrint(format("Data Stock: (Position: %s) (%.1f%%)", playerName, stand_flow));
				
				if(stand_flow >= ::rs_cp.trulySaveFlow + ::rs_cp.loadIntervalFlow){
					::rs_cp.trulySaveFlow = stand_flow;
					::rs_cp.debugPrint("\x04" + format("Checkpoint saved: (Position: %s) (%.1f%%)", playerName, stand_flow));
					if(::rs_cp.saveAnnounce >= 1){
						//::rs_cp_print.printLang("checkpoint_saved", {playerName = playerName, stand_flow = stand_flow});
						::rs_cp_print.printLang("checkpoint_saved");
						if(::rs_cp.saveAnnounce == 2) ::rs_cp.emitAmbientSoundOnAll(::rs_cp.sndName_Notice);
					}
				}
			}
			
			return ::rs_cp.thinkInterval;
		}
		AddThinkToEnt(dummy, "saveSurvivorsDataThink");
	}
	
	
	function OnGameEvent_player_say(params)
	{
		local player = GetPlayerFromUserID(params.userid);
		local chat = params.text.tolower();
		
		local arr = split(chat," ");
		local chatlen = arr.len(); //空白で区切った文字列の数
		if(chatlen <= 0) return;
		
		if(arr[0] == "!rscp"){
			if(chatlen < 2){
				ClientPrint(player, 3, "!rscp [off/on/list/restore]");
				// "off = このチャプターのみ復元を無効化する。" + "\n"
				// "on = このチャプターの復元を再度有効化する。" + "\n"
				// "list = このチャプターの復元ライブラリを一覧表示する。" + "\n"
				// "restore previous = 1つ前の復元地点に復元する。" + "\n"
				// "restore <flow> = 指定flow以下で最も近い復元地点に復元する。" + "\n");
				return;
			}
			
			if(arr[1] == "off"){
				local gt_data = {};
				RestoreTable("rs_table", gt_data);
				gt_data["restoreDisabled"] <- true;
				SaveTable("rs_table", gt_data);
				::rs_cp_print.printLang("restore_off");
				return;
			}
			if(arr[1] == "on"){
				local gt_data = {};
				RestoreTable("rs_table", gt_data);
				gt_data["restoreDisabled"] <- false;
				SaveTable("rs_table", gt_data);
				::rs_cp_print.printLang("restore_on");
				return;
			}
			if(arr[1] == "list"){
				local history_list = ::rs_cp.getRestoreLibraryList();
				if(history_list.len() <= 0){
					ClientPrint(player, 3, "Restore Library: empty");
					return;
				}

				local bucket_list = [];
				foreach(entry in history_list){
					if(!("bucketFlow" in entry))
						continue;

					local inserted = false;
					for(local i = 0; i < bucket_list.len(); i++){
						if(entry.bucketFlow < bucket_list[i]){
							bucket_list.insert(i, entry.bucketFlow);
							inserted = true;
							break;
						}
					}
					if(!inserted)
						bucket_list.append(entry.bucketFlow);
				}

				local text = "\x01" + "Restore Library:";
				foreach(bucket in bucket_list){
					local adds = (bucket == ::rs_cp.lastRestoreLibraryBucket) ? "\x04"+bucket+"*"+"\x01" : bucket;
					text += " " + adds;
				}
				ClientPrint(player, 3, text);
				return;
			}
			if(arr[1] == "restore"){ //手動で復元
				if(chatlen < 3){
					ClientPrint(player, 3, "!rscp restore [previous/<flow>]");
					return;
				}

				local target_bucket = -1;

				if(arr[2] == "previous"){
					if(::rs_cp.lastRestoreLibraryBucket < 0){
						ClientPrint(player, 3, "No previous restore point.");
						return;
					}

					target_bucket = ::rs_cp.findPreviousRestoreLibraryBucket(::rs_cp.lastRestoreLibraryBucket);
					if(target_bucket < 0){
						ClientPrint(player, 3, "No previous restore point.");
						return;
					}
				}
				else{
					try{
						local target_flow = arr[2].tofloat();
						target_bucket = ::rs_cp.findRestoreLibraryBucketByFlow(target_flow);
					}
					catch(e){
						ClientPrint(player, 3, "!rscp restore [previous/<flow>]");
						return;
					}

					if(target_bucket < 0){
						ClientPrint(player, 3, "No restore point found.");
						return;
					}
				}

				if(::rs_cp.restoreFromLibraryBucket(target_bucket))
					ClientPrint(player, 3, format("Restored to Flow %.1f", target_bucket.tofloat()));
				else
					ClientPrint(player, 3, "Restore failed.");

				return;
			}
		}
		/*if(arr[0] == "!getiv"){
			local inventoryData = ::rs_cp.GetPlayerAllInventory(player);
			
			local data = {};
            data.list <- [];
			local row = {};
			row["invdata"] <- inventoryData;
			data.list.append(row);
			SaveTable("rs_survivors", data);

			foreach (slotName, itemData in inventoryData)
			{
				if (itemData == null || itemData.len() == 0)
				{
					ClientPrint(player, 3, slotName + " = empty");
					continue;
				}

				foreach (key, value in itemData)
				{
					ClientPrint(player, 3, slotName + "." + key + " = " + value);
				}
			}
		}
		if(arr[0] == "!resiv"){
			local data = {};
			RestoreTable("rs_survivors", data);
			if (data == null || !("list" in data))
				return;

			foreach (row in data.list){
				::rs_cp.RestorePlayerAllInventory(player, row.invdata);
			}
		}
		*/
	}
	
	// 人間がいれば人間プレイヤーの中で決め、人間がいなければBotの中で決める
	function getSurvivorStandFlow()
	{
		local human_client = null;
		local bot_client = null;
		local human_flow = (::rs_cp.getSurvFlowType == 1) ? -1 : 100;
		local bot_flow = (::rs_cp.getSurvFlowType == 1) ? -1 : 100;
		local human_pos = Vector(0,0,0);
		local bot_pos = Vector(0,0,0);

		for(local surv; surv = Entities.FindByClassname(surv, "player");){
			if(!surv.IsValid() || surv.IsDead() || surv.IsDying() || surv.GetZombieType() != 9 || ::rs_cp.IsSurvivorInCheckpoint(surv))
				continue;
			
			local playerName = surv.GetPlayerName();
			if(NetProps.GetPropInt(surv, "m_StuckLast") > 0){
				::rs_cp.debugPrint("m_StuckLast | " + playerName);
				continue;
			}
			
			if(surv.IsHangingFromLedge()){
				::rs_cp.debugPrint("Hanging | " + playerName);
				continue;
			}
			
			if(::rs_cp.exclude_IncapSurv && surv.IsIncapacitated()){
				//::rs_cp.debugPrint("Incapacitated | " + playerName);
				continue;
			}
			
			if(::rs_cp.exclude_DominatedSurv && surv.IsDominatedBySpecialInfected()){
				//::rs_cp.debugPrint("Dominated | " + playerName);
				continue;
			}
			
			local movetype = NetProps.GetPropInt(surv, "movetype");
			if(movetype == 4 || movetype == 9){
				::rs_cp.debugPrint(format("movetype: %s | %s", (movetype == 4)?"FLY":"LADDER", playerName));
				continue;
			}
			
			local origin = surv.GetOrigin();
			local new_pos = ::rs_cp.getGroundPosition(surv, origin);
			if(fabs(origin.z - new_pos.z) > 2000) new_pos = origin;
			if(!::rs_cp.isValidNavPos(new_pos, playerName))
				continue;
			
			local fl = GetCurrentFlowPercentForPlayer(surv);

			if(IsPlayerABot(surv)){
				if((::rs_cp.getSurvFlowType == 1 && fl > bot_flow) || (::rs_cp.getSurvFlowType == 2 && fl < bot_flow)){
					bot_flow = fl;
					bot_client = surv;
					bot_pos = new_pos;
				}
			}
			else{
				if((::rs_cp.getSurvFlowType == 1 && fl > human_flow) || (::rs_cp.getSurvFlowType == 2 && fl < human_flow)){
					human_flow = fl;
					human_client = surv;
					human_pos = new_pos;
				}
			}
		}

		if(human_client != null)
			return [human_client, human_pos, human_flow];

		return [bot_client, bot_pos, bot_flow];
	}
	function isValidNavPos(pos, playerName)
	{		
		local area = NavMesh.GetNavArea(pos, 120.0);
		if(area == null)
			area = NavMesh.GetNearestNavArea(pos, 200.0, false, true);
		if(area == null || !area.IsValid()){
			::rs_cp.debugPrint("Nav: area null | " + playerName);
			return false;
		}

		local dz = fabs(pos.z - area.GetZ(pos));
		if(dz > 512.0){
			::rs_cp.debugPrint("Nav: z mismatch | " + playerName);
			return false;
		}

		if(area.IsDegenerate()){
			::rs_cp.debugPrint("Nav: degenerate | " + playerName);
			return false;
		}

		local acid = Entities.FindByClassnameWithin(null, "insect_swarm", pos, 220.0);
		if(area.IsDamaging() && acid == null){
			::rs_cp.debugPrint("Nav: damaging | " + playerName);
			return false;
		}

		if(area.IsUnderwater()){
			::rs_cp.debugPrint("Nav: underwater | " + playerName);
			return false;
		}

		if(area.IsBlocked(2, true)){
			::rs_cp.debugPrint("Nav: blocked | " + playerName);
			return false;
		}

		if(area.HasAvoidanceObstacle(72.0)){
			::rs_cp.debugPrint("Nav: avoidance obstacle | " + playerName);
			return false;
		}

		if(area.HasAttributes(1073741824)){ // NAV_MESH_HAS_ELEVATOR
			::rs_cp.debugPrint("Nav: HAS_ELEVATOR | " + playerName);
			return false;
		}

		if(area.HasAttributes(128)){ // AVOID
			::rs_cp.debugPrint("Nav: AVOID | " + playerName);
			return false;
		}

		if(area.HasAttributes(32768)){ // CLIFF
			::rs_cp.debugPrint("Nav: CLIFF | " + playerName);
			return false;
		}

		if(area.HasAttributes(256)){ // TRANSIENT
			::rs_cp.debugPrint("Nav: TRANSIENT | " + playerName);
			return false;
		}

		if(area.HasAttributes(16)){ // STOP
			::rs_cp.debugPrint("Nav: STOP | " + playerName);
			return false;
		}

		if(area.HasAttributes(16384)){ // OBSTACLE_TOP
			::rs_cp.debugPrint("Nav: OBSTACLE_TOP | " + playerName);
			return false;
		}

		if(area.HasAttributes(134217728)){ // NAV_MESH_FLOW_BLOCKED
			::rs_cp.debugPrint("Nav: FLOW_BLOCKED | " + playerName);
			return false;
		}

		if(area.HasAttributes(268435456)){ // NAV_MESH_OUTSIDE_WORLD
			::rs_cp.debugPrint("Nav: OUTSIDE_WORLD | " + playerName);
			return false;
		}

		if(area.HasAttributes(-2147483648)){ // NAV_MESH_NAV_BLOCKER
			::rs_cp.debugPrint("Nav: NAV_BLOCKER | " + playerName);
			return false;
		}

		return true;
	}
	function getGroundPosition(player, origin)
	{
		local end_pos = origin + Vector(0, 0, -10000);
		local m_trace = { start = origin, end = end_pos, ignore = player, mask = 33636363 };
		TraceLine(m_trace);
		
		return m_trace.pos;
	}
	
	// ダウン中は取得できるが、死亡中は取得できない。
	function GetPlayerAllInventory(player)
	{
		local savedData = {
			slot0 = {},
			slot1 = {},
			slot2 = {},
			slot3 = {},
			slot4 = {},
			slot5 = {},
			Held = {}
		};

		local inventoryTable = {};
		GetInvTable(player, inventoryTable);

		foreach (slotName, itemEntity in inventoryTable) {
			if (!itemEntity)
				continue;

			local itemData = {};
			itemData.classname <- itemEntity.GetClassname();

			if (slotName == "slot0" || slotName == "slot1") {
				itemData.clip <- itemEntity.Clip1();
				
				if (slotName == "slot0") {
					itemData.ammo_type <- NetProps.GetPropInt(itemEntity, "m_iPrimaryAmmoType");
					itemData.ammo <- NetProps.GetPropIntArray(player, "m_iAmmo", itemData.ammo_type);
					itemData.upgrade_bits <- NetProps.GetPropInt(itemEntity, "m_upgradeBitVec");
					itemData.upgraded_ammo_loaded <- NetProps.GetPropInt(itemEntity, "m_nUpgradedPrimaryAmmoLoaded");
				}

				if (slotName == "slot1") {
					if (itemData.classname == "weapon_pistol") {
						itemData.is_dual_pistol <- NetProps.GetPropInt(itemEntity, "m_hasDualWeapons");
					}
					else if (itemData.classname == "weapon_melee") {
						local melee_name = NetProps.GetPropString(itemEntity, "m_strMapSetScriptName");
						itemData.melee_script_name <- (melee_name != null) ? melee_name : "";
					}
				}
			}

			savedData[slotName] = itemData;
		}

		return savedData;
	}
	function RestorePlayerAllInventory(player, savedData)
	{
		local currentInventory = {};
		GetInvTable(player, currentInventory);

		foreach (slotName, itemEntity in currentInventory) {
			if(itemEntity)
				itemEntity.Kill();
		}
		//同時に処理すると、GiveItemで渡したアイテムまでKillしてしまうので、遅延
		::raya_timer.AddTimer(0.01, false, ::rs_cp.RestorePlayerAllInventory_Delay, {player = player, savedData = savedData} );
	}
	function RestorePlayerAllInventory_Delay(params)
	{
		local player = params.player;
		local savedData = params.savedData;
		
		//デバッグ用
		/*foreach (slotName, itemData in savedData)
		{
			if (itemData == null || itemData.len() == 0)
			{
				ClientPrint(player, 3, slotName + " = empty");
				continue;
			}

			foreach (key, value in itemData)
			{
				ClientPrint(player, 3, slotName + "." + key + " = " + value);
			}
		}*/
		
		local is_slot0_ok = true;
		local is_slot1_ok = true;

		if("slot0" in savedData && savedData.slot0.len() > 0)
			player.GiveItem(savedData.slot0.classname);
		else
			is_slot0_ok = false;

		if("slot1" in savedData && savedData.slot1.len() > 0) {
			if (savedData.slot1.classname == "weapon_melee") {
				if ("melee_script_name" in savedData.slot1 && savedData.slot1.melee_script_name != "") {
					player.GiveItem(savedData.slot1.melee_script_name);
				}
				else {
					player.GiveItem("weapon_melee");
				}
			}
			else {
				player.GiveItem(savedData.slot1.classname);

				if (savedData.slot1.classname == "weapon_pistol" && ("is_dual_pistol" in savedData.slot1) && savedData.slot1.is_dual_pistol) {
					player.GiveItem("weapon_pistol");
				}
			}
		}
		else
			is_slot1_ok = false;
		

		if("slot2" in savedData && savedData.slot2.len() > 0)
			player.GiveItem(savedData.slot2.classname);

		if("slot3" in savedData && savedData.slot3.len() > 0)
			player.GiveItem(savedData.slot3.classname);
		
		if("slot4" in savedData && savedData.slot4.len() > 0)
			player.GiveItem(savedData.slot4.classname);

		if("slot5" in savedData && savedData.slot5.len() > 0)
			player.GiveItem(savedData.slot5.classname);

		if(::rs_cp.giveWepapon_AtLeast > 0){
			local is_all_empty =
			(!("slot0" in savedData) || savedData.slot0.len() == 0) &&
			(!("slot1" in savedData) || savedData.slot1.len() == 0) &&
			(!("slot2" in savedData) || savedData.slot2.len() == 0) &&
			(!("slot3" in savedData) || savedData.slot3.len() == 0) &&
			(!("slot4" in savedData) || savedData.slot4.len() == 0) &&
			(!("slot5" in savedData) || savedData.slot5.len() == 0);
			
			if(is_all_empty){
				player.GiveItem("weapon_pistol");
				is_slot1_ok = false;
				
				if(::rs_cp.giveWepapon_AtLeast == 2){
					local tier1_wep = ["smg", "smg_silenced", "smg_mp5", "pumpshotgun", "shotgun_chrome"];
					player.GiveItem("weapon_"+tier1_wep[RandomInt(0, tier1_wep.len()-1)]);
					is_slot0_ok = true;
				}
			}
		}

		local restoredInv = {};
		GetInvTable(player, restoredInv);
		
		if(is_slot0_ok && ("slot0" in restoredInv) && restoredInv.slot0)
		{
			if("clip" in savedData.slot0) //前面のAmmo
				restoredInv.slot0.SetClip1(savedData.slot0.clip);
			
			if(::rs_cp.giveAmmo_Multiply == -1){ // セットの指定がなければ
				if(("ammo" in savedData.slot0) && ("ammo_type" in savedData.slot0))
					NetProps.SetPropIntArray(player, "m_iAmmo", savedData.slot0.ammo, savedData.slot0.ammo_type);
			}
			else{
				local AmmoType = NetProps.GetPropInt(restoredInv.slot0, "m_iPrimaryAmmoType");
				local MaxAmmo = ::rs_cp.getMaxAmmo(restoredInv.slot0, AmmoType);
				NetProps.SetPropIntArray(player, "m_iAmmo", floor(MaxAmmo * ::rs_cp.giveAmmo_Multiply), AmmoType);
			}

			if("upgrade_bits" in savedData.slot0)
				NetProps.SetPropInt(restoredInv.slot0, "m_upgradeBitVec", savedData.slot0.upgrade_bits);

			if("upgraded_ammo_loaded" in savedData.slot0)
				NetProps.SetPropInt(restoredInv.slot0, "m_nUpgradedPrimaryAmmoLoaded", savedData.slot0.upgraded_ammo_loaded);
		}

		if(is_slot1_ok && ("slot1" in restoredInv) && restoredInv.slot1)
		{
			restoredInv.slot1.SetClip1(savedData.slot1.clip);
		}
	}
	
	function getMaxAmmo(weapon, AmmoType)
	{		
		if (weapon.GetClassname().find("weapon_") == null)
			return 0;
		
		if ( AmmoType == 1 || AmmoType == 2 )
			return Convars.GetFloat( "ammo_pistol_max" ).tointeger();
		else if ( AmmoType == 3 )
			return Convars.GetFloat( "ammo_assaultrifle_max" ).tointeger();
		else if ( AmmoType == 5 )
			return Convars.GetFloat( "ammo_smg_max" ).tointeger();
		else if ( AmmoType == 6 )
			return Convars.GetFloat( "ammo_m60_max" ).tointeger();
		else if ( AmmoType == 7 )
			return Convars.GetFloat( "ammo_shotgun_max" ).tointeger();
		else if ( AmmoType == 8 )
			return Convars.GetFloat( "ammo_autoshotgun_max" ).tointeger();
		else if ( AmmoType == 9 )
			return Convars.GetFloat( "ammo_huntingrifle_max" ).tointeger();
		else if ( AmmoType == 10 )
			return Convars.GetFloat( "ammo_sniperrifle_max" ).tointeger();
		else if ( AmmoType == 17 )
			return Convars.GetFloat( "ammo_grenadelauncher_max" ).tointeger();
		else if ( AmmoType == 18 )
			return Convars.GetFloat( "ammo_adrenaline_max" ).tointeger();
		else if ( AmmoType == 19 )
			return Convars.GetFloat( "ammo_chainsaw_max" ).tointeger();
		
		return 0;
	}
	
	function OnGameEvent_finale_start(params)
	{
		::rs_cp.isFinaleStart = true;
		::rs_cp.debugPrint("Stop Save: finale_start");
	}
	function OnGameEvent_gauntlet_finale_start(params)
	{
		::rs_cp.isFinaleStart = true;
		::rs_cp.debugPrint("Stop Save: gauntlet_finale_start");
	}
	function isHordeNow()
	{
		local pending = Director.GetPendingMobCount();

		local msg = "\x05"+"Pending: "+pending;		

		if(pending > 0){
			::rs_cp.debugPrint(msg);	
			return true;
		}

		return ::rs_cp.isCI_Rush_MoreThan_Idle(msg);
	}
	// 突撃中のCIが アイドル状態のCI より多いかどうかの判定。多ければホードの可能性大
	// MobRush = 生存者めがけて向かってきているかどうか
	function isCI_Rush_MoreThan_Idle(msg)
	{
		local ct_rush = 0; local ct_idle = 0;
		local ent = null;
		while (ent = Entities.FindByClassname(ent, "infected"))
		{
			if (ent.IsValid() && NetProps.GetPropInt(ent, "m_lifeState") == 0)
			{
				if(NetProps.GetPropInt(ent, "m_mobRush"))
					ct_rush++;
				else
					ct_idle++;
			}
		}
		
		::rs_cp.debugPrint(msg + format(", Idle: %d, Rush: %d", ct_idle, ct_rush));
		
		return (ct_rush > ct_idle);
	}
	
	function Effect_FadeScreen(player, red = 0, green = 0, blue = 0, alpha = 255, _duration = 5.0, _holdtime = 5.0, modulate = false, fadeFrom = false)
	{
		local flags = 4;
		if (modulate)
			flags = flags | 2;
		if (fadeFrom)
			flags = flags | 1;
		
		local spawn =
		{
			classname = "env_fade",
			duration = _duration,
			holdtime = _holdtime,
			renderamt = 255,
			rendercolor = red + " " + green + " " + blue,
			spawnflags = flags,
			targetname = "fade_screen" + UniqueString(),
		};
		
		local env_fade = g_ModeScript.CreateSingleSimpleEntityFromTable(spawn);
		DoEntFire("!self", "Alpha", alpha.tostring(), 0.0, null, env_fade);
		DoEntFire("!self", "Fade", "", 0.0, player, env_fade);
		DoEntFire("!self", "Kill", "", _duration + _holdtime, null, env_fade);
		
		return env_fade;
	}
	
	function IsSurvivorInCheckpoint(survivor)
	{
		local area = survivor.GetLastKnownArea();
		return (area && area.IsValid() && area.HasSpawnAttributes(2048));
	}
	
	function emitAmbientSoundOnAll(soundname, volume = 1.0, soundlevel = 350, pitch = 100)
	{
		local playerEnt = null
		while(playerEnt = Entities.FindByClassname(playerEnt, "player"))
		{
			EmitAmbientSoundOn(soundname, volume, pitch, soundlevel, playerEnt);
		}
	}
	
	function debugPrint(msg){
		if(::rs_cp.debug){
			local host = GetListenServerHost();
			if(host != null && host.IsValid()){
				local tbl = {};
				LocalTime( tbl );
				local hms = tbl.hour + ":" + tbl.minute + ":" + tbl.second;
				ClientPrint(host, 3, format("\x01[debug][%s] %s", hms, msg));
			}
		}
	}
	
	function save_ems_settings()
	{
		local vars = FileToString(dir_setting);
		if((vars == null) || (vars != null && vars.find(format("version: %s", version)) == null))
		{
			StringToFile(dir_setting,
				format("// <RSCP> version: %s", version) + "\n"
				+ "// Enter only the values included in [] below." + "\n\n"

				+ "// [0.1 ~ 60.0]" + "\n"
				+ "// Interval of the timer that performs data save processing." + "\n"
				+ "// A smaller value reduces save misses, but may increase load depending on the environment." + "\n"
				+ format("thinkInterval = %.1f", ::rs_cp.thinkInterval) + "\n\n"

				+ "// [1 ~ 99]" + "\n"
				+ "// Interval of map progress used for load points." + "\n"
				+ "// If set to 20, the load point is updated each time Flow advances by 20% or more." + "\n"
				+ "// The latest updated load point is always used for restoration." + "\n"
				+ "loadIntervalFlow = " + ::rs_cp.loadIntervalFlow + "\n\n"

				+ "// [1 ~ 20]" + "\n"
				+ "// Interval of Flow used to store stock data." + "\n"
				+ "// Smaller values save more frequently, but increase the amount of data." + "\n"
				+ "stockFlow = " + ::rs_cp.stockFlow + "\n\n"

				+ "// [-1 | 1 ~ 50]" + "\n"
				+ "// If the team is wiped during a horde, restore from a stock point at least this much Flow behind the current position." + "\n"
				+ "// Because horde detection cannot be returned immediately, a save may still occur during a panic event." + "\n"
				+ "// In that case, restoring after a gate has opened and similar situations may cause the run to get stuck." + "\n"
				+ "// -1 disables this." + "\n"
				+ "hordeBehindFlow = " + ::rs_cp.hordeBehindFlow + "\n\n"

				+ "// [0.1 ~ 60.0]" + "\n"
				+ "// Number of seconds to keep panic-event detection active after the zombie rush is judged to have calmed down." + "\n"
				+ "// Even during an actual panic event, zombie activity can temporarily settle." + "\n"
				+ "// If the detection is cleared too quickly, saving may occur during the panic event." + "\n"
				+ format("disablePanicDelay = %.1f", ::rs_cp.disablePanicDelay) + "\n\n"

				+ "// [1 | 2]" + "\n"
				+ "// Type of survivor selected as the reference." + "\n"
				+ "// 1 = survivor with the highest Flow, 2 = survivor with the lowest Flow." + "\n"
				+ "getSurvFlowType = " + ::rs_cp.getSurvFlowType + "\n\n"

				+ "// [true | false]" + "\n"
				+ "// If true, incapacitated survivors are not selected." + "\n"
				+ "exclude_IncapSurv = " + ::rs_cp.exclude_IncapSurv + "\n\n"

				+ "// [true | false]" + "\n"
				+ "// If true, survivors pinned by Special Infected are not selected." + "\n"
				+ "exclude_DominatedSurv = " + ::rs_cp.exclude_DominatedSurv + "\n\n"

				+ "// [true | false]" + "\n"
				+ "// If true, saving is disabled while fighting a Tank." + "\n"
				+ "noSave_DuringTankInPlay = " + ::rs_cp.noSave_DuringTankInPlay + "\n\n"

				+ "// [-1 | 50 ~ 100]" + "\n"
				+ "// Do not save after the specified Flow." + "\n"
				+ "// This stops the save-processing timer." + "\n"
				+ "noSave_AfterFlow = " + ::rs_cp.noSave_AfterFlow + "\n\n"

				+ "// [1 | 2]" + "\n"
				+ "// Timing for performing restoration." + "\n"
				+ "// 1 = immediately at round start, 2 = after leaving the saferoom." + "\n"
				+ "// On some add-on maps, leaving-the-saferoom may be detected even while still inside the saferoom." + "\n"
				+ "restoreTiming = " + ::rs_cp.restoreTiming + "\n\n"

				+ "// [0 ~ 2]" + "\n"
				+ "// Whether to notify when a save occurs at a loadIntervalFlow checkpoint." + "\n"
				+ "// 0 = disabled, 1 = print only, 2 = print and sound." + "\n"
				+ "saveAnnounce = " + ::rs_cp.saveAnnounce + "\n\n"

				+ "// [\"string\"]" + "\n"
				+ "// Sound script used for the save notification when saveAnnounce is 2." + "\n"
				+ "sndName_Notice = \"" + ::rs_cp.sndName_Notice + "\"" + "\n\n"

				+ "// [-1 | 1 ~ 1800]" + "\n"
				+ "// After restoration succeeds, prevent zombies from spawning behind the team for the specified number of seconds while fighting a Tank." + "\n"
				+ "// This is meant to prevent the retreat route from being blocked by CI spawning behind the team." + "\n"
				+ "// -1 disables this." + "\n"
				+ "prohibitBehindTime = " + ::rs_cp.prohibitBehindTime + "\n\n"

				+ "// [true | false]" + "\n"
				+ "// If true, fade to black during restoration." + "\n"
				+ "// This may not work if the map itself already performs a fade-out." + "\n"
				+ "fadeOut_Restore = " + ::rs_cp.fadeOut_Restore + "\n\n"

				+ "// [\"string\"]" + "\n"
				+ "// Sound script used during restoration." + "\n"
				+ "// If left blank, no sound is played." + "\n"
				+ "sndName_Restore = \"" + ::rs_cp.sndName_Restore + "\"" + "\n\n"

				+ "// [0 ~ 2]" + "\n"
				+ "// Minimum weapon to give after restoration succeeds if the inventory is empty." + "\n"
				+ "// 0 = give nothing (not recommended), 1 = pistol only, 2 = pistol and a Tier 1 weapon." + "\n"
				+ "giveWepapon_AtLeast = " + ::rs_cp.giveWepapon_AtLeast + "\n\n"

				+ "// [-1 | 0.0 ~ 1.0]" + "\n"
				+ "// Set primary-weapon ammo to the specified multiplier." + "\n"
				+ "// -1 means do not set ammo." + "\n"
				+ format("giveAmmo_Multiply = %.1f", ::rs_cp.giveAmmo_Multiply) + "\n\n"

				+ "// [true | false]" + "\n"
				+ "// If true, restore HP." + "\n"
				+ "// If false, keep the HP from immediately after round start." + "\n"
				+ "restoreHP = " + ::rs_cp.restoreHP + "\n\n"

				+ "// [-1 | 2 ~ 100]" + "\n"
				+ "// If HP is below the specified value when restored, set HP to that value." + "\n"
				+ "// -1 disables this." + "\n"
				+ "restoreHP_AtLeast = " + ::rs_cp.restoreHP_AtLeast + "\n\n"

				+ "// [0 ~ 3]" + "\n"
				+ "// HP adjustment pattern used when restoreHP_AtLeast is 2 or higher." + "\n"
				+ "// 0 = compensate with real HP." + "\n"
				+ "// 1 = compensate with temporary HP." + "\n"
				+ "// 2 = if real HP is insufficient, add real HP and keep temporary HP as is." + "\n"
				+ "// 3 = if real HP is insufficient, add real HP and keep only the temporary HP that remains after reaching the target value." + "\n"
				+ "restoreHP_Type = " + ::rs_cp.restoreHP_Type + "\n\n"

				+ "// [true | false]" + "\n"
				+ "// If true, notify only the server host about internal processing details." + "\n"
				+ "debug = " + ::rs_cp.debug + "\n"
			);
		}
	}
	function load_ems_settings()
	{
		local vars = FileToString(dir_setting);
		if(vars == null)
			return;

		::rs_cp.settingsLoadWarnings = [];

		local parsed = {};
		local lines = split(vars, "\n");

		foreach(raw_line in lines){
			local line = ::rs_cp.trimSettingText(raw_line);
			if(line.len() <= 0)
				continue;

			// コメント行は無視
			if(line.len() >= 2 && line[0].tochar() == "/" && line[1].tochar() == "/")
				continue;

			local pair = split(line, "=");
			if(pair.len() < 2)
				continue;

			local key = ::rs_cp.trimSettingText(pair[0]);

			local value_text = "";
			for(local i = 1; i < pair.len(); i++){
				if(i > 1)
					value_text += "=";
				value_text += pair[i];
			}
			value_text = ::rs_cp.trimSettingText(value_text);

			if(key.len() <= 0)
				continue;

			parsed[key] <- ::rs_cp.parseSettingValue(value_text);
		}

		local setting_keys = [
			"thinkInterval",
			"loadIntervalFlow",
			"stockFlow",
			"hordeBehindFlow",
			"disablePanicDelay",
			"getSurvFlowType",
			"exclude_IncapSurv",
			"exclude_DominatedSurv",
			"noSave_DuringTankInPlay",
			"noSave_AfterFlow",
			"restoreTiming",
			"saveAnnounce",
			"sndName_Notice",
			"prohibitBehindTime",
			"fadeOut_Restore",
			"sndName_Restore",
			"giveWepapon_AtLeast",
			"giveAmmo_Multiply",
			"restoreHP",
			"restoreHP_AtLeast",
			"restoreHP_Type",
			"debug"
		];

		foreach(key in setting_keys){
			if(key in parsed)
				::rs_cp.applyLoadedSettingValue(key, parsed[key]);
		}
	}
	function trimSettingText(text)
	{
		local start = 0;
		local last = text.len() - 1;

		while(start <= last){
			local ch = text[start].tochar();
			if(ch == " " || ch == "\t" || ch == "\r" || ch == "\n")
				start++;
			else
				break;
		}

		while(last >= start){
			local ch = text[last].tochar();
			if(ch == " " || ch == "\t" || ch == "\r" || ch == "\n")
				last--;
			else
				break;
		}

		local result = "";
		for(local i = start; i <= last; i++)
			result += text[i].tochar();

		return result;
	}
	function parseSettingValue(text)
	{
		local trimmed = ::rs_cp.trimSettingText(text);
		if(trimmed.len() <= 0)
			return "";

		// "string"
		if(trimmed.len() >= 2 && trimmed[0].tochar() == "\"" && trimmed[trimmed.len()-1].tochar() == "\""){
			local inner = "";
			for(local i = 1; i < trimmed.len()-1; i++)
				inner += trimmed[i].tochar();
			return inner;
		}

		// bool
		local lower = trimmed.tolower();
		if(lower == "true")
			return true;
		if(lower == "false")
			return false;

		// int / float
		local has_dot = false;
		local digit_count = 0;
		for(local i = 0; i < trimmed.len(); i++){
			local ch = trimmed[i].tochar();

			if(i == 0 && (ch == "-" || ch == "+"))
				continue;

			if(ch == "."){
				if(has_dot)
					return trimmed;
				has_dot = true;
				continue;
			}

			if(ch >= "0" && ch <= "9"){
				digit_count++;
				continue;
			}

			return trimmed;
		}

		if(digit_count <= 0)
			return trimmed;

		return has_dot ? trimmed.tofloat() : trimmed.tointeger();
	}
	function applyLoadedSettingValue(key, value)
	{
		if(!(key in ::rs_cp))
			return;

		local default_value = ::rs_cp[key];
		local typeA = typeof default_value;
		local typeB = typeof value;

		if(typeA == typeB){
			::rs_cp[key] = value;
			return;
		}

		// int <-> float
		if(typeA == "integer" && typeB == "float"){
			::rs_cp[key] = value.tointeger();
			return;
		}
		if(typeA == "float" && typeB == "integer"){
			::rs_cp[key] = value.tofloat();
			return;
		}

		::rs_cp.settingsLoadWarnings.append(
			format("Invalid type or value for setting '\x04%s\x01' in rscp_settings.txt. Expected %s, got %s.", key, typeA, typeB)
		);
	}
	
	/*
	*	GetScriptScope()やinstance自体を保存すると、ゲームを切断したときやbotと人間が切り替わった時にリセットされてしまう。
	*	そのため、「同じ生存者」を再特定するための自前IDを用意し、
	*		RestoreTable() で保存済みデータを読む → 今いる全生存者を列挙する → その中から 保存していた自前IDが一致する entity を探す
	*/
    function EnsureSurvivorUID(ent)
    {
        if (ent == null || !ent.IsValid())
            return null;

		ent.ValidateScriptScope();
        local scope = ent.GetScriptScope();
        if (!("SurvivorUID" in scope)){
            scope.SurvivorUID <- ::rs_cp.g_NextSurvivorUID++;
			//ClientPrint(null,3,format("g_NextSurvivorUID %d", ::rs_cp.g_NextSurvivorUID));
		}

        return scope.SurvivorUID;
    }
    function FindSurvivorByUID(uid)
    {
        local ent = null;
        while (ent = Entities.FindByClassname(ent, "player"))
        {
            if (ent == null || !ent.IsValid())
                continue;

            local scope = ent.GetScriptScope();
            if (!("SurvivorUID" in scope))
                continue;

            if (scope.SurvivorUID == uid)
                return ent;
        }

        return null;
    }
	function transferUID(oldEnt, newEnt)
	{
		if (oldEnt == null || newEnt == null) return;
		if (!oldEnt.IsValid() || !newEnt.IsValid()) return;
		
		local oldScope = oldEnt.GetScriptScope();
		
		if ("SurvivorUID" in oldScope)
		{
			newEnt.ValidateScriptScope();
			local newScope = newEnt.GetScriptScope();
			newScope.SurvivorUID <- oldScope.SurvivorUID;
		}
		else
		{
			::rs_cp.EnsureSurvivorUID(newEnt);
		}
	}
	OnGameEvent_player_bot_replace = function(params) {
        local player = GetPlayerFromUserID(params.player);
        local bot = GetPlayerFromUserID(params.bot);
        ::rs_cp.transferUID(player, bot);
    }

    OnGameEvent_bot_player_replace = function(params) {
        local bot = GetPlayerFromUserID(params.bot);
        local player = GetPlayerFromUserID(params.player);
        ::rs_cp.transferUID(bot, player);
    }
}

__CollectEventCallbacks(::rs_cp, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);