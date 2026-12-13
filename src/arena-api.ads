-- Integer host ABI. The page maps these numbers to words.

with Interfaces;

package Arena.API is

   Error_Line : Integer := 0;

   procedure Aa_Init
   with Export, Convention => C, External_Name => "aa_init";

   function Aa_Set_Seed (Seed : Interfaces.Unsigned_32) return Integer
   with Export, Convention => C, External_Name => "aa_set_seed";

   function Aa_Reroll return Integer
   with Export, Convention => C, External_Name => "aa_reroll";

   function Aa_Begin return Integer
   with Export, Convention => C, External_Name => "aa_begin";

   function Aa_Step return Integer
   with Export, Convention => C, External_Name => "aa_step";

   function Aa_Run_Day return Integer
   with Export, Convention => C, External_Name => "aa_run_day";

   function Aa_Run_All return Integer
   with Export, Convention => C, External_Name => "aa_run_all";

   function Aa_Sponsor (Who : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_sponsor";

   function Aa_Place_Bet
     (Who, Market, Day, Stake : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_place_bet";

   function Aa_Replay (Index : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_replay";

   procedure Aa_End_Replay
   with Export, Convention => C, External_Name => "aa_end_replay";

   function Aa_Odds (Who, Market, Day : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_odds";

   function Aa_Points return Integer
   with Export, Convention => C, External_Name => "aa_points";

   function Aa_Reserved return Integer
   with Export, Convention => C, External_Name => "aa_reserved";

   function Aa_Season return Integer
   with Export, Convention => C, External_Name => "aa_season";

   function Aa_Seed return Interfaces.Unsigned_32
   with Export, Convention => C, External_Name => "aa_seed";

   function Aa_Started return Integer
   with Export, Convention => C, External_Name => "aa_started";

   function Aa_Finished return Integer
   with Export, Convention => C, External_Name => "aa_finished";

   function Aa_Viewing return Integer
   with Export, Convention => C, External_Name => "aa_viewing";

   function Aa_Phase return Integer
   with Export, Convention => C, External_Name => "aa_phase";

   function Aa_Day return Integer
   with Export, Convention => C, External_Name => "aa_day";

   function Aa_Hash return Interfaces.Unsigned_32
   with Export, Convention => C, External_Name => "aa_hash";

   function Aa_Sim_Hash return Interfaces.Unsigned_32
   with Export, Convention => C, External_Name => "aa_sim_hash";

   function Aa_Winner return Integer
   with Export, Convention => C, External_Name => "aa_winner";

   function Aa_Alive return Integer
   with Export, Convention => C, External_Name => "aa_alive";

   function Aa_Closure return Integer
   with Export, Convention => C, External_Name => "aa_closure";

   function Aa_Tribute_Count return Integer
   with Export, Convention => C, External_Name => "aa_tribute_count";

   function Aa_District_Count return Integer
   with Export, Convention => C, External_Name => "aa_district_count";

   function Aa_Cost_Reroll return Integer
   with Export, Convention => C, External_Name => "aa_cost_reroll";

   function Aa_Cost_Sponsor return Integer
   with Export, Convention => C, External_Name => "aa_cost_sponsor";

   function Aa_Min_Stake return Integer
   with Export, Convention => C, External_Name => "aa_min_stake";

   function Aa_Start_Points return Integer
   with Export, Convention => C, External_Name => "aa_start_points";

   function Aa_Max_Days return Integer
   with Export, Convention => C, External_Name => "aa_max_days";

   function Aa_Tribute (Who, Field : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_tribute";

   function Aa_Name_Len (Who : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_name_len";

   function Aa_Name_Byte (Who, Index : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_name_byte";

   function Aa_Dist_Len (District : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_dist_len";

   function Aa_Dist_Byte (District, Index : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_dist_byte";

   function Aa_Event_Count return Integer
   with Export, Convention => C, External_Name => "aa_event_count";

   function Aa_Event (Index, Field : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_event";

   function Aa_Fallen_Count (Day : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_fallen_count";

   function Aa_Fallen (Day, Index : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_fallen";

   function Aa_History_Count return Integer
   with Export, Convention => C, External_Name => "aa_history_count";

   function Aa_History (Index, Field : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_history";

   function Aa_Hist_Seed (Index : Integer) return Interfaces.Unsigned_32
   with Export, Convention => C, External_Name => "aa_hist_seed";

   function Aa_Hist_Len (Index : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_hist_len";

   function Aa_Hist_Byte (Index, Pos : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_hist_byte";

   function Aa_Victor_Count return Integer
   with Export, Convention => C, External_Name => "aa_victor_count";

   function Aa_Victor (Index, Field : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_victor";

   function Aa_Vic_Len (Index : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_vic_len";

   function Aa_Vic_Byte (Index, Pos : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_vic_byte";

   function Aa_District (District, Field : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_district";

   function Aa_Bet_Count return Integer
   with Export, Convention => C, External_Name => "aa_bet_count";

   function Aa_Bet (Index, Field : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_bet";

   function Aa_Bet_Len (Index : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_bet_len";

   function Aa_Bet_Byte (Index, Pos : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_bet_byte";

   function Aa_Open_Bets return Integer
   with Export, Convention => C, External_Name => "aa_open_bets";

   function Aa_Action_Count return Integer
   with Export, Convention => C, External_Name => "aa_action_count";

   function Aa_Action (Index, Field : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_action";

   function Aa_Error_Line return Integer
   with Export, Convention => C, External_Name => "aa_error_line";

   function Aa_Export_Len return Integer
   with Export, Convention => C, External_Name => "aa_export_len";

   function Aa_Export_Byte (Index : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_export_byte";

   procedure Aa_Import_Begin
   with Export, Convention => C, External_Name => "aa_import_begin";

   function Aa_Import_Byte (Index, Value : Integer) return Integer
   with Export, Convention => C, External_Name => "aa_import_byte";

   function Aa_Import_End return Integer
   with Export, Convention => C, External_Name => "aa_import_end";

end Arena.API;
