-- Types for the Lantern Cull. Integer rules, fixed bounds, no heap.

with Interfaces;

package Arena is

   Version_Major : constant := 0;
   Version_Minor : constant := 1;

   District_Count : constant := 12;
   Tribute_Count  : constant := 24;
   Name_Max       : constant := 22;
   Max_Events     : constant := 240;
   Max_Days       : constant := 8;
   Max_Phases     : constant := Max_Days * 2;
   Max_Fallen     : constant := Tribute_Count;
   Max_History    : constant := 24;
   Max_Victors    : constant := 24;
   Max_Bets       : constant := 40;
   Max_Open       : constant := 6;
   Max_Actions    : constant := 80;
   Save_Max       : constant := 16384;
   Point_Cap      : constant := 1_000_000;

   Starting_Points : constant := 1000;
   Reroll_Cost     : constant := 50;
   Sponsor_Cost    : constant := 40;
   Min_Stake       : constant := 10;
   Stipend_Amount  : constant := 100;
   Stipend_Below   : constant := 10;
   Odds_Min        : constant := 1_100;
   Odds_Max        : constant := 80_000;

   Ok         : constant := 0;
   Err_State  : constant := 2;
   Err_Points : constant := 3;
   Err_Index  : constant := 4;
   Err_Bet    : constant := 5;
   Err_Save   : constant := 7;

   Market_Win     : constant := 1;
   Market_Top3    : constant := 2;
   Market_Survive : constant := 3;

   Act_Seed    : constant := 1;
   Act_Reroll  : constant := 2;
   Act_Begin   : constant := 3;
   Act_Bet     : constant := 4;
   Act_Sponsor : constant := 5;
   Act_Step    : constant := 6;

   -- Event codes. A, B and N are the integer fields the page turns into words.
   Ev_Opening     : constant := 1;
   Ev_Dawn        : constant := 2;
   Ev_Night       : constant := 3;
   Ev_Alliance    : constant := 4;
   Ev_Fight_Wound : constant := 5;
   Ev_Fight_Kill  : constant := 6;
   Ev_Hazard_Wound : constant := 7;
   Ev_Hazard_Kill : constant := 8;
   Ev_Supply      : constant := 9;
   Ev_Sponsor     : constant := 10;
   Ev_Betray      : constant := 11;
   Ev_Rest        : constant := 12;
   Ev_Steal       : constant := 13;
   Ev_Recap       : constant := 14;
   Ev_Winner      : constant := 15;
   Ev_Close       : constant := 16;

   subtype District_Id is Integer range 1 .. District_Count;
   subtype Tribute_Id is Integer range 1 .. Tribute_Count;
   subtype Day_Id is Integer range 1 .. Max_Days;
   subtype Phase_Id is Integer range 1 .. Max_Phases;
   subtype Event_Count_T is Integer range 0 .. Max_Events;
   subtype Point_Count is Integer range 0 .. Point_Cap;
   subtype Odds_Millis is Integer range Odds_Min .. Odds_Max;
   subtype Stat_Value is Integer range 1 .. 100;
   subtype Health_Value is Integer range 0 .. 100;
   subtype Season_Count is Integer range 1 .. 100_000;

   type Event_Rec is record
      Code : Integer range 1 .. 16 := Ev_Opening;
      A    : Integer range 0 .. 255 := 0;
      B    : Integer range 0 .. 255 := 0;
      N    : Integer range 0 .. 255 := 0;
      Day  : Integer range 0 .. Max_Days := 0;
   end record;

   type Tribute is record
      Name       : String (1 .. Name_Max) := [others => ' '];
      Name_Len   : Integer range 0 .. Name_Max := 0;
      District   : District_Id := 1;
      Strength   : Stat_Value := 1;
      Cunning    : Stat_Value := 1;
      Endurance  : Stat_Value := 1;
      Rating     : Stat_Value := 1;
      Health     : Health_Value := 100;
      Alive      : Boolean := False;
      Kills      : Integer range 0 .. Tribute_Count := 0;
      Supplies   : Integer range 0 .. 5 := 0;
      Wound      : Integer range 0 .. 3 := 0;
      Ally       : Integer range 0 .. Tribute_Count := 0;
      Placement  : Integer range 0 .. Tribute_Count := 0;
      Death_Day  : Integer range 0 .. Max_Days := 0;
   end record;

   type District_Stat is record
      Wins       : Natural := 0;
      Best_Kills : Integer range 0 .. Tribute_Count := 0;
      Seasons    : Natural := 0;
   end record;

   type Victor is record
      Name      : String (1 .. Name_Max) := [others => ' '];
      Name_Len  : Integer range 0 .. Name_Max := 0;
      District  : District_Id := 1;
      Season    : Natural := 0;
      Kills     : Integer range 0 .. Tribute_Count := 0;
      Rating    : Stat_Value := 1;
      Used      : Boolean := False;
   end record;

   type Notable_List is array (1 .. 4) of Integer range 0 .. 16;
   type Sponsor_List is array (Phase_Id) of Integer range 0 .. Tribute_Count;

   type History_Rec is record
      Used      : Boolean := False;
      Season    : Natural := 0;
      District  : District_Id := 1;
      Kills     : Integer range 0 .. Tribute_Count := 0;
      Rating    : Stat_Value := 1;
      Seed      : Interfaces.Unsigned_32 := 1;
      Name      : String (1 .. Name_Max) := [others => ' '];
      Name_Len  : Integer range 0 .. Name_Max := 0;
      Notable   : Notable_List := [others => 0];
      Sponsors  : Sponsor_List := [others => 0];
   end record;

   type Bet_Rec is record
      Used    : Boolean := False;
      Open    : Boolean := False;
      Season  : Natural := 0;
      Tribute : Tribute_Id := 1;
      Market  : Integer range 1 .. 3 := Market_Win;
      Day     : Integer range 0 .. Max_Days := 0;
      Stake    : Point_Count := 0;
      Odds     : Odds_Millis := Odds_Min;
      Won      : Boolean := False;
      Name     : String (1 .. Name_Max) := [others => ' '];
      Name_Len : Integer range 0 .. Name_Max := 0;
   end record;

   type Action_Rec is record
      Code : Integer range 0 .. 6 := 0;
      A    : Natural := 0;
      B    : Natural := 0;
      N    : Natural := 0;
   end record;

   type Event_List is array (1 .. Max_Events) of Event_Rec;
   type Tribute_List is array (Tribute_Id) of Tribute;
   type Fallen_Count is array (Day_Id) of Integer range 0 .. Max_Fallen;
   type Fallen_Grid is array (Day_Id, 1 .. Max_Fallen) of
     Integer range 0 .. Tribute_Count;
   type District_List is array (District_Id) of District_Stat;
   type Victor_List is array (1 .. Max_Victors) of Victor;
   type History_List is array (1 .. Max_History) of History_Rec;
   type Bet_List is array (1 .. Max_Bets) of Bet_Rec;
   type Action_List is array (1 .. Max_Actions) of Action_Rec;

   type World is record
      Points        : Point_Count := Starting_Points;
      Reserved      : Point_Count := 0;
      Season        : Season_Count := 1;
      Seed          : Interfaces.Unsigned_32 := 1;
      Rng           : Interfaces.Unsigned_32 := 1;
      Reroll_Count  : Natural := 0;
      Field_Ready   : Boolean := False;
      Started       : Boolean := False;
      Finished      : Boolean := False;
      Phase_Done    : Integer range 0 .. Max_Phases := 0;
      Event_Count   : Event_Count_T := 0;
      Events        : Event_List := [others => <>];
      Tributes      : Tribute_List := [others => <>];
      Fallen_N      : Fallen_Count := [others => 0];
      Fallen        : Fallen_Grid := [others => [others => 0]];
      Sponsors      : Sponsor_List := [others => 0];
      Districts     : District_List := [others => <>];
      Victor_Count  : Integer range 0 .. Max_Victors := 0;
      Victors       : Victor_List := [others => <>];
      History_Count : Integer range 0 .. Max_History := 0;
      History       : History_List := [others => <>];
      Bet_Count     : Integer range 0 .. Max_Bets := 0;
      Bets          : Bet_List := [others => <>];
      Open_Bets     : Integer range 0 .. Max_Open := 0;
      Action_Count  : Integer range 0 .. Max_Actions := 0;
      Actions       : Action_List := [others => <>];
      Closure_Kills : Integer range 0 .. Tribute_Count := 0;
   end record;

   subtype Save_Index is Integer range 1 .. Save_Max;
   type Save_Buffer is array (Save_Index) of Interfaces.Unsigned_8;

end Arena;
