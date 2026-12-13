with Ada.Text_IO;
with Interfaces;
with Arena.API;
with Arena.Engine;
with Arena.Store;
with Arena;

procedure Smoke is
   use Ada.Text_IO;
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_8;
   use Arena;

   procedure Check (Cond : Boolean; Msg : String) is
   begin
      if not Cond then
         Put_Line ("FAIL " & Msg);
         pragma Assert (Cond);
      end if;
   end Check;

   function Play (Seed : Interfaces.Unsigned_32) return World is
      W    : World;
      Code : Integer;
   begin
      Engine.Init (W);
      Engine.Set_Seed (W, Seed, Code);
      Check (Code = Ok, "set seed");
      Engine.Begin_Games (W, Code);
      Check (Code = Ok, "begin");
      Engine.Run_All (W);
      Check (W.Finished, "finished");
      return W;
   end Play;

   procedure Check_Field (W : World) is
      Seen  : array (Tribute_Id) of Boolean := [others => False];
      Alive : Natural := 0;
      Per   : array (District_Id) of Natural := [others => 0];
   begin
      for T in Tribute_Id loop
         Check (W.Tributes (T).Placement in Tribute_Id, "placement range");
         Check (not Seen (W.Tributes (T).Placement), "placement unique");
         Seen (W.Tributes (T).Placement) := True;
         Per (W.Tributes (T).District) := Per (W.Tributes (T).District) + 1;
         if W.Tributes (T).Alive then
            Alive := Alive + 1;
            Check (W.Tributes (T).Placement = 1, "winner is first");
         else
            Check (W.Tributes (T).Health = 0, "dead health");
         end if;
         Check (W.Tributes (T).Name_Len > 2, "name");
      end loop;
      Check (Alive = 1, "one alive");
      for D in District_Id loop
         Check (Per (D) = 2, "two per district");
      end loop;
   end Check_Field;

   W, View, Copy : World;
   Code          : Integer;
   H1, H2        : Interfaces.Unsigned_32;
   Points_Before : Point_Count;
   Odds_Win      : Natural;
   Closure_Sum : Natural := 0;
   Phase_Sum   : Natural := 0;
   Winner : Tribute_Id;
begin
   for Seed in 1 .. 20 loop
      W := Play (Interfaces.Unsigned_32 (Seed));
      Check_Field (W);
      Closure_Sum := Closure_Sum + W.Closure_Kills;
      Phase_Sum := Phase_Sum + W.Phase_Done;
      Check (W.History_Count = 1, "one history");
      Check (W.Victor_Count = 1, "one victor");
   end loop;
   Put_Line ("closure_total" & Natural'Image (Closure_Sum)
     & " phase_total" & Natural'Image (Phase_Sum));
   Check (Closure_Sum <= 60, "closure not the whole cull");

   W := Play (42);
   Check_Field (W);
   H1 := Engine.Sim_Hash (W);
   Engine.Replay (W, 1, View, Code);
   Check (Code = Ok, "replay");
   Check (Engine.Sim_Hash (View) = H1, "replay hash");
   Check (View.Tributes (1).Name = W.Tributes (1).Name, "replay name");

   Engine.Init (W);
   Engine.Set_Seed (W, 42, Code);
   Engine.Begin_Games (W, Code);
   Engine.Sponsor (W, 1, Code);
   Check (Code = Ok, "sponsor");
   Check (W.Points = Starting_Points - Sponsor_Cost, "sponsor cost");
   Engine.Run_All (W);
   H2 := Engine.Sim_Hash (W);
   Check (H2 /= H1, "sponsor changes the cull");
   Put_Line ("hash 42 " & H1'Image);
   Put_Line ("hash 42 sponsor " & H2'Image);
   Engine.Replay (W, 1, View, Code);
   Check (Engine.Sim_Hash (View) = H2, "sponsor replay");

   Engine.Init (W);
   Engine.Set_Seed (W, 42, Code);
   Odds_Win := Engine.Odds (W, 1, Market_Win, 1);
   Check (Odds_Win in Odds_Min .. Odds_Max, "odds range");
   Points_Before := W.Points;
   Engine.Place_Bet (W, 1, Market_Win, 0, 100, Code);
   Check (Code = Ok, "bet");
   Check (W.Points = Points_Before - 100, "stake held");
   Engine.Reroll (W, Code);
   Check (Code = Err_State, "no reroll after a bet");
   Check (W.Points = Points_Before - 100, "reroll did not charge");
   Engine.Place_Bet (W, 2, Market_Top3, 0, 50, Code);
   Check (Code = Ok, "top3");
   Engine.Place_Bet (W, 3, Market_Survive, 3, 40, Code);
   Check (Code = Ok, "survive");
   Engine.Begin_Games (W, Code);
   Engine.Place_Bet (W, 4, Market_Win, 0, 10, Code);
   Check (Code = Err_State, "no bet after the start");
   Engine.Run_All (W);
   Check (W.Open_Bets = 0, "bets settled");
   Check (W.Reserved = 0, "book clear");
   Winner := 1;
   for T in Tribute_Id loop
      if W.Tributes (T).Alive then
         Winner := T;
      end if;
   end loop;
   if Winner = 1 then
      Check (W.Points > Points_Before - 190, "winning ticket paid");
   end if;

   Engine.Init (W);
   Engine.Set_Seed (W, 7, Code);
   Points_Before := W.Points;
   Engine.Reroll (W, Code);
   Check (Code = Ok, "reroll");
   Check (W.Points = Points_Before - Reroll_Cost, "reroll cost");
   Engine.Set_Seed (W, 7, Code);
   H1 := Engine.Sim_Hash (W);
   Engine.Init (Copy);
   Engine.Set_Seed (Copy, 7, Code);
   Check (Engine.Sim_Hash (Copy) = H1, "same seed same field");

   W := Play (99);
   H1 := Engine.State_Hash (W);
   Engine.Set_Seed (W, 100, Code);
   Check (W.Season = 2, "next season");
   Check (W.History_Count = 1, "history kept");
   Check (not W.Started, "new field not started");
   Engine.Begin_Games (W, Code);
   Engine.Run_All (W);
   Check (W.History_Count = 2, "second cull recorded");
   Check (W.Season = 2, "season holds until the next call");

   declare
      A, B   : Save_Buffer;
      La, Lb : Natural;
      OK     : Boolean;
      Keep   : World;
   begin
      Store.Export (W, A, La);
      Store.Export (W, B, Lb);
      Check (La = Lb and then La > 32, "save length");
      for I in 1 .. La loop
         Check (A (I) = B (I), "save stable");
      end loop;
      Keep := W;
      Engine.Init (Copy);
      Store.Import (Copy, A, La, OK);
      Check (OK, "import");
      Check (Engine.State_Hash (Copy) = Engine.State_Hash (Keep), "save hash");
      A (10) := A (10) xor 16#FF#;
      Store.Import (Copy, A, La, OK);
      Check (not OK, "bad save rejected");
      Check (Engine.State_Hash (Copy) = Engine.State_Hash (Keep), "bad save kept");
   end;

   Engine.Init (Copy);
   Engine.Set_Seed (Copy, 42, Code);
   API.Aa_Init;
   Check (API.Aa_Set_Seed (42) = Ok, "api seed");
   Check (API.Aa_Sim_Hash = Engine.Sim_Hash (Copy), "api matches engine");
   Check (API.Aa_Tribute_Count = Tribute_Count, "api count");

   Put_Line ("native ok");
end Smoke;
