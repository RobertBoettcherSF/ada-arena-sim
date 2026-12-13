with Arena.Engine;
with Arena.Store;

package body Arena.API is

   W        : World;
   Preview  : World;
   Viewing  : Boolean := False;
   Save_Buf : Save_Buffer;
   Save_Len : Natural := 0;
   Imp      : Save_Buffer;
   Imp_Len  : Natural := 0;

   function Shown_Finished return Boolean is
   begin
      if Viewing then
         return Preview.Finished;
      else
         return W.Finished;
      end if;
   end Shown_Finished;

   function Shown_Tribute (Id : Tribute_Id) return Tribute is
   begin
      if Viewing then
         return Preview.Tributes (Id);
      else
         return W.Tributes (Id);
      end if;
   end Shown_Tribute;

   function Shown_Event (Index : Positive) return Event_Rec is
   begin
      if Viewing then
         return Preview.Events (Index);
      else
         return W.Events (Index);
      end if;
   end Shown_Event;

   function Shown_Event_Count return Natural is
   begin
      if Viewing then
         return Preview.Event_Count;
      else
         return W.Event_Count;
      end if;
   end Shown_Event_Count;

   function Shown_Phase return Natural is
   begin
      if Viewing then
         return Preview.Phase_Done;
      else
         return W.Phase_Done;
      end if;
   end Shown_Phase;

   procedure Drop_View is
   begin
      Viewing := False;
   end Drop_View;

   procedure Aa_Init is
   begin
      Engine.Init (W);
      Engine.Init (Preview);
      Viewing := False;
      Error_Line := 0;
      Save_Len := 0;
      Imp_Len := 0;
   end Aa_Init;

   function Aa_Set_Seed (Seed : Interfaces.Unsigned_32) return Integer is
      Code : Integer;
   begin
      Drop_View;
      Engine.Set_Seed (W, Seed, Code);
      return Code;
   end Aa_Set_Seed;

   function Aa_Reroll return Integer is
      Code : Integer;
   begin
      Drop_View;
      Engine.Reroll (W, Code);
      return Code;
   end Aa_Reroll;

   function Aa_Begin return Integer is
      Code : Integer;
   begin
      Drop_View;
      Engine.Begin_Games (W, Code);
      return Code;
   end Aa_Begin;

   function Aa_Step return Integer is
   begin
      if Viewing or else not W.Started then
         return Err_State;
      end if;
      if W.Finished then
         return 1;
      end if;
      Engine.Step (W);
      if W.Finished then
         return 1;
      end if;
      return Ok;
   end Aa_Step;

   function Aa_Run_Day return Integer is
   begin
      if Viewing or else not W.Started then
         return Err_State;
      end if;
      Engine.Run_Day (W);
      if W.Finished then
         return 1;
      end if;
      return Ok;
   end Aa_Run_Day;

   function Aa_Run_All return Integer is
   begin
      if Viewing or else not W.Started then
         return Err_State;
      end if;
      Engine.Run_All (W);
      if W.Finished then
         return 1;
      end if;
      return Ok;
   end Aa_Run_All;

   function Aa_Sponsor (Who : Integer) return Integer is
      Code : Integer;
   begin
      if Who not in Tribute_Id then
         return Err_Index;
      end if;
      Drop_View;
      Engine.Sponsor (W, Who, Code);
      return Code;
   end Aa_Sponsor;

   function Aa_Place_Bet (Who, Market, Day, Stake : Integer) return Integer is
      Code : Integer;
   begin
      if Who not in Tribute_Id then
         return Err_Index;
      end if;
      Drop_View;
      Engine.Place_Bet (W, Who, Market, Day, Stake, Code);
      return Code;
   end Aa_Place_Bet;

   function Aa_Replay (Index : Integer) return Integer is
      Code : Integer;
   begin
      if Index < 1 then
         return Err_Index;
      end if;
      Engine.Replay (W, Index, Preview, Code);
      if Code = Ok then
         Viewing := True;
      end if;
      return Code;
   end Aa_Replay;

   procedure Aa_End_Replay is
   begin
      Viewing := False;
   end Aa_End_Replay;

   function Aa_Odds (Who, Market, Day : Integer) return Integer is
   begin
      if Who not in Tribute_Id or else Market not in Market_Win .. Market_Survive
      then
         return -1;
      end if;
      if Market = Market_Survive and then Day not in Day_Id then
         return -1;
      end if;
      return Engine.Odds
        (W, Who, Market, (if Market = Market_Survive then Day else 1));
   end Aa_Odds;

   function Aa_Points return Integer is
   begin
      return W.Points;
   end Aa_Points;

   function Aa_Reserved return Integer is
   begin
      return W.Reserved;
   end Aa_Reserved;

   function Aa_Season return Integer is
   begin
      return W.Season;
   end Aa_Season;

   function Aa_Seed return Interfaces.Unsigned_32 is
   begin
      if Viewing then
         return Preview.Seed;
      end if;
      return W.Seed;
   end Aa_Seed;

   function Aa_Started return Integer is
   begin
      if Viewing then
         return (if Preview.Started then 1 else 0);
      end if;
      return (if W.Started then 1 else 0);
   end Aa_Started;

   function Aa_Finished return Integer is
   begin
      return (if Shown_Finished then 1 else 0);
   end Aa_Finished;

   function Aa_Viewing return Integer is
   begin
      return (if Viewing then 1 else 0);
   end Aa_Viewing;

   function Aa_Phase return Integer is
   begin
      return Shown_Phase;
   end Aa_Phase;

   function Aa_Day return Integer is
      Phase : constant Natural := Shown_Phase;
   begin
      if Phase = 0 then
         return 0;
      end if;
      return (Phase + 1) / 2;
   end Aa_Day;

   function Aa_Hash return Interfaces.Unsigned_32 is
   begin
      return Engine.State_Hash (W);
   end Aa_Hash;

   function Aa_Sim_Hash return Interfaces.Unsigned_32 is
   begin
      if Viewing then
         return Engine.Sim_Hash (Preview);
      end if;
      return Engine.Sim_Hash (W);
   end Aa_Sim_Hash;

   function Aa_Winner return Integer is
      Finished : Boolean;
   begin
      if Viewing then
         Finished := Preview.Finished;
      else
         Finished := W.Finished;
      end if;
      if not Finished then
         return 0;
      end if;
      for T in Tribute_Id loop
         if Shown_Tribute (T).Alive then
            return T;
         end if;
      end loop;
      return 0;
   end Aa_Winner;

   function Aa_Alive return Integer is
      N : Natural := 0;
   begin
      for T in Tribute_Id loop
         if Shown_Tribute (T).Alive then
            N := N + 1;
         end if;
      end loop;
      return N;
   end Aa_Alive;

   function Aa_Closure return Integer is
   begin
      if Viewing then
         return Preview.Closure_Kills;
      end if;
      return W.Closure_Kills;
   end Aa_Closure;

   function Aa_Tribute_Count return Integer is
   begin
      return Tribute_Count;
   end Aa_Tribute_Count;

   function Aa_District_Count return Integer is
   begin
      return District_Count;
   end Aa_District_Count;

   function Aa_Cost_Reroll return Integer is
   begin
      return Reroll_Cost;
   end Aa_Cost_Reroll;

   function Aa_Cost_Sponsor return Integer is
   begin
      return Sponsor_Cost;
   end Aa_Cost_Sponsor;

   function Aa_Min_Stake return Integer is
   begin
      return Min_Stake;
   end Aa_Min_Stake;

   function Aa_Start_Points return Integer is
   begin
      return Starting_Points;
   end Aa_Start_Points;

   function Aa_Max_Days return Integer is
   begin
      return Max_Days;
   end Aa_Max_Days;

   function Aa_Tribute (Who, Field : Integer) return Integer is
      T : Tribute;
   begin
      if Who not in Tribute_Id then
         return -1;
      end if;
      T := Shown_Tribute (Who);
      case Field is
         when 1 => return T.District;
         when 2 => return T.Strength;
         when 3 => return T.Cunning;
         when 4 => return T.Endurance;
         when 5 => return T.Rating;
         when 6 => return T.Health;
         when 7 => return (if T.Alive then 1 else 0);
         when 8 => return T.Kills;
         when 9 => return T.Supplies;
         when 10 => return T.Wound;
         when 11 => return T.Ally;
         when 12 => return T.Placement;
         when 13 => return T.Death_Day;
         when others => return -1;
      end case;
   end Aa_Tribute;

   function Aa_Name_Len (Who : Integer) return Integer is
   begin
      if Who not in Tribute_Id then
         return 0;
      end if;
      return Shown_Tribute (Who).Name_Len;
   end Aa_Name_Len;

   function Aa_Name_Byte (Who, Index : Integer) return Integer is
      T : Tribute;
   begin
      if Who not in Tribute_Id then
         return 0;
      end if;
      T := Shown_Tribute (Who);
      if Index < 1 or else Index > T.Name_Len then
         return 0;
      end if;
      return Character'Pos (T.Name (Index));
   end Aa_Name_Byte;

   function Aa_Dist_Len (District : Integer) return Integer is
      Buf : String (1 .. 16);
      Len : Natural;
   begin
      if District not in District_Id then
         return 0;
      end if;
      Engine.District_Label (District, Buf, Len);
      return Len;
   end Aa_Dist_Len;

   function Aa_Dist_Byte (District, Index : Integer) return Integer is
      Buf : String (1 .. 16);
      Len : Natural;
   begin
      if District not in District_Id then
         return 0;
      end if;
      Engine.District_Label (District, Buf, Len);
      if Index < 1 or else Index > Len then
         return 0;
      end if;
      return Character'Pos (Buf (Index));
   end Aa_Dist_Byte;

   function Aa_Event_Count return Integer is
   begin
      return Shown_Event_Count;
   end Aa_Event_Count;

   function Aa_Event (Index, Field : Integer) return Integer is
      E : Event_Rec;
   begin
      if Index < 1 or else Index > Shown_Event_Count then
         return -1;
      end if;
      E := Shown_Event (Index);
      case Field is
         when 1 => return E.Code;
         when 2 => return E.A;
         when 3 => return E.B;
         when 4 => return E.N;
         when 5 => return E.Day;
         when others => return -1;
      end case;
   end Aa_Event;

   function Aa_Fallen_Count (Day : Integer) return Integer is
   begin
      if Day not in Day_Id then
         return 0;
      end if;
      if Viewing then
         return Preview.Fallen_N (Day);
      end if;
      return W.Fallen_N (Day);
   end Aa_Fallen_Count;

   function Aa_Fallen (Day, Index : Integer) return Integer is
      N : Natural;
   begin
      if Day not in Day_Id then
         return 0;
      end if;
      if Viewing then
         N := Preview.Fallen_N (Day);
      else
         N := W.Fallen_N (Day);
      end if;
      if Index < 1 or else Index > N then
         return 0;
      end if;
      if Viewing then
         return Preview.Fallen (Day, Index);
      end if;
      return W.Fallen (Day, Index);
   end Aa_Fallen;

   function Aa_History_Count return Integer is
   begin
      return W.History_Count;
   end Aa_History_Count;

   function Aa_History (Index, Field : Integer) return Integer is
   begin
      if Index < 1 or else Index > W.History_Count then
         return -1;
      end if;
      case Field is
         when 1 => return W.History (Index).Season;
         when 2 => return W.History (Index).District;
         when 3 => return W.History (Index).Kills;
         when 4 => return W.History (Index).Rating;
         when others => return -1;
      end case;
   end Aa_History;

   function Aa_Hist_Seed (Index : Integer) return Interfaces.Unsigned_32 is
   begin
      if Index < 1 or else Index > W.History_Count then
         return 0;
      end if;
      return W.History (Index).Seed;
   end Aa_Hist_Seed;

   function Aa_Hist_Len (Index : Integer) return Integer is
   begin
      if Index < 1 or else Index > W.History_Count then
         return 0;
      end if;
      return W.History (Index).Name_Len;
   end Aa_Hist_Len;

   function Aa_Hist_Byte (Index, Pos : Integer) return Integer is
   begin
      if Index < 1 or else Index > W.History_Count then
         return 0;
      end if;
      if Pos < 1 or else Pos > W.History (Index).Name_Len then
         return 0;
      end if;
      return Character'Pos (W.History (Index).Name (Pos));
   end Aa_Hist_Byte;

   function Aa_Victor_Count return Integer is
   begin
      return W.Victor_Count;
   end Aa_Victor_Count;

   function Aa_Victor (Index, Field : Integer) return Integer is
   begin
      if Index < 1 or else Index > W.Victor_Count then
         return -1;
      end if;
      case Field is
         when 1 => return W.Victors (Index).District;
         when 2 => return W.Victors (Index).Season;
         when 3 => return W.Victors (Index).Kills;
         when 4 => return W.Victors (Index).Rating;
         when others => return -1;
      end case;
   end Aa_Victor;

   function Aa_Vic_Len (Index : Integer) return Integer is
   begin
      if Index < 1 or else Index > W.Victor_Count then
         return 0;
      end if;
      return W.Victors (Index).Name_Len;
   end Aa_Vic_Len;

   function Aa_Vic_Byte (Index, Pos : Integer) return Integer is
   begin
      if Index < 1 or else Index > W.Victor_Count then
         return 0;
      end if;
      if Pos < 1 or else Pos > W.Victors (Index).Name_Len then
         return 0;
      end if;
      return Character'Pos (W.Victors (Index).Name (Pos));
   end Aa_Vic_Byte;

   function Aa_District (District, Field : Integer) return Integer is
   begin
      if District not in District_Id then
         return -1;
      end if;
      case Field is
         when 1 => return W.Districts (District).Wins;
         when 2 => return W.Districts (District).Best_Kills;
         when 3 => return W.Districts (District).Seasons;
         when others => return -1;
      end case;
   end Aa_District;

   function Aa_Bet_Count return Integer is
   begin
      return W.Bet_Count;
   end Aa_Bet_Count;

   function Aa_Bet (Index, Field : Integer) return Integer is
   begin
      if Index < 1 or else Index > W.Bet_Count then
         return -1;
      end if;
      case Field is
         when 1 => return W.Bets (Index).Season;
         when 2 => return W.Bets (Index).Tribute;
         when 3 => return W.Bets (Index).Market;
         when 4 => return W.Bets (Index).Day;
         when 5 => return W.Bets (Index).Stake;
         when 6 => return W.Bets (Index).Odds;
         when 7 => return (if W.Bets (Index).Open then 1 else 0);
         when 8 => return (if W.Bets (Index).Won then 1 else 0);
         when others => return -1;
      end case;
   end Aa_Bet;

   function Aa_Bet_Len (Index : Integer) return Integer is
   begin
      if Index < 1 or else Index > W.Bet_Count then
         return 0;
      end if;
      return W.Bets (Index).Name_Len;
   end Aa_Bet_Len;

   function Aa_Bet_Byte (Index, Pos : Integer) return Integer is
   begin
      if Index < 1 or else Index > W.Bet_Count then
         return 0;
      end if;
      if Pos < 1 or else Pos > W.Bets (Index).Name_Len then
         return 0;
      end if;
      return Character'Pos (W.Bets (Index).Name (Pos));
   end Aa_Bet_Byte;

   function Aa_Open_Bets return Integer is
   begin
      return W.Open_Bets;
   end Aa_Open_Bets;

   function Aa_Action_Count return Integer is
   begin
      return W.Action_Count;
   end Aa_Action_Count;

   function Aa_Action (Index, Field : Integer) return Integer is
   begin
      if Index < 1 or else Index > W.Action_Count then
         return -1;
      end if;
      case Field is
         when 1 => return W.Actions (Index).Code;
         when 2 => return W.Actions (Index).A;
         when 3 => return W.Actions (Index).B;
         when 4 => return W.Actions (Index).N;
         when others => return -1;
      end case;
   end Aa_Action;

   function Aa_Error_Line return Integer is
   begin
      return Error_Line;
   end Aa_Error_Line;

   function Aa_Export_Len return Integer is
   begin
      Store.Export (W, Save_Buf, Save_Len);
      return Save_Len;
   end Aa_Export_Len;

   function Aa_Export_Byte (Index : Integer) return Integer is
   begin
      if Index < 1 or else Index > Save_Len then
         return -1;
      end if;
      return Integer (Save_Buf (Index));
   end Aa_Export_Byte;

   procedure Aa_Import_Begin is
   begin
      Imp_Len := 0;
   end Aa_Import_Begin;

   function Aa_Import_Byte (Index, Value : Integer) return Integer is
   begin
      if Index < 1 or else Index > Save_Max or else Value < 0 or else Value > 255
      then
         return Err_Save;
      end if;
      Imp (Index) := Interfaces.Unsigned_8 (Value);
      if Index > Imp_Len then
         Imp_Len := Index;
      end if;
      return Ok;
   end Aa_Import_Byte;

   function Aa_Import_End return Integer is
      Good : Boolean;
   begin
      Store.Import (W, Imp, Imp_Len, Good);
      Viewing := False;
      if Good then
         return Ok;
      end if;
      return Err_Save;
   end Aa_Import_End;

end Arena.API;
