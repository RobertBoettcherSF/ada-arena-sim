with Arena.Names;

package body Arena.Engine is

   use type Interfaces.Unsigned_32;

   function Next (S : in out Interfaces.Unsigned_32) return Interfaces.Unsigned_32 is
      use Interfaces;
   begin
      S := S xor Shift_Left (S, 13);
      S := S xor Shift_Right (S, 17);
      S := S xor Shift_Left (S, 5);
      if S = 0 then
         S := 16#6D2B79F5#;
      end if;
      return S;
   end Next;

   function Rand (W : in out World; N : Positive) return Natural is
      use Interfaces;
      X : Unsigned_32;
   begin
      pragma Assert (N <= 10_000);
      X := Next (W.Rng);
      return Natural (X mod Unsigned_32 (N));
   end Rand;

   function Mix (S : Interfaces.Unsigned_32; N : Interfaces.Unsigned_32)
     return Interfaces.Unsigned_32
   is
      use Interfaces;
      X : Unsigned_32 := S xor (N * 16#9E3779B9#);
   begin
      X := X xor Shift_Right (X, 16);
      X := X * 16#7FEB352D#;
      X := X xor Shift_Right (X, 15);
      if X = 0 then
         X := 1;
      end if;
      return X;
   end Mix;

   procedure Log (W : in out World; Code : Natural; A, B, N : Natural) is
   begin
      pragma Assert (Code <= 6);
      if W.Action_Count = Max_Actions then
         for I in 1 .. Max_Actions - 1 loop
            W.Actions (I) := W.Actions (I + 1);
         end loop;
      else
         W.Action_Count := W.Action_Count + 1;
      end if;
      W.Actions (W.Action_Count) := (Code => Code, A => A, B => B, N => N);
   end Log;

   procedure Log_Seed (W : in out World; Kind : Natural) is
      use Interfaces;
      Hi : constant Natural := Natural (Shift_Right (W.Seed, 16));
      Lo : constant Natural := Natural (W.Seed and 16#FFFF#);
   begin
      Log (W, Kind, Hi, Lo, W.Reroll_Count);
   end Log_Seed;

   procedure Add_Event
     (W : in out World; Code, A, B, N : Natural; Day : Natural) is
   begin
      pragma Assert (W.Event_Count < Max_Events);
      pragma Assert (Code in 1 .. 16);
      pragma Assert (A <= 255 and then B <= 255 and then N <= 255);
      pragma Assert (Day <= Max_Days);
      W.Event_Count := W.Event_Count + 1;
      W.Events (W.Event_Count) :=
        (Code => Code, A => A, B => B, N => N, Day => Day);
   end Add_Event;

   function Count_Alive (W : World) return Natural is
      N : Natural := 0;
   begin
      for T in Tribute_Id loop
         if W.Tributes (T).Alive then
            N := N + 1;
         end if;
      end loop;
      return N;
   end Count_Alive;

   function Nth_Alive (W : World; N : Positive) return Tribute_Id is
      Seen  : Natural := 0;
      Found : Tribute_Id := Tribute_Id'First;
   begin
      for T in Tribute_Id loop
         if W.Tributes (T).Alive then
            Seen := Seen + 1;
            if Seen = N then
               Found := T;
               exit;
            end if;
         end if;
      end loop;
      pragma Assert (Seen = N);
      return Found;
   end Nth_Alive;

   function Draw_Alive (W : in out World) return Tribute_Id is
      Alive : constant Natural := Count_Alive (W);
      Pick  : Positive;
   begin
      pragma Assert (Alive >= 1);
      Pick := 1 + Rand (W, Alive);
      return Nth_Alive (W, Pick);
   end Draw_Alive;

   procedure Compose
     (Dest : out String; Len : out Natural; First, Last : String) is
      P : Integer := Dest'First;
   begin
      pragma Assert (First'Length + Last'Length + 1 <= Dest'Length);
      for J in Dest'Range loop
         Dest (J) := ' ';
      end loop;
      for C of First loop
         Dest (P) := C;
         P := P + 1;
      end loop;
      Dest (P) := ' ';
      P := P + 1;
      for C of Last loop
         Dest (P) := C;
         P := P + 1;
      end loop;
      Len := P - Dest'First;
   end Compose;

   function Same_Name (A, B : Tribute) return Boolean is
   begin
      if A.Name_Len = 0 or else A.Name_Len /= B.Name_Len then
         return False;
      end if;
      for I in 1 .. A.Name_Len loop
         if A.Name (I) /= B.Name (I) then
            return False;
         end if;
      end loop;
      return True;
   end Same_Name;

   procedure Bias_Of (D : District_Id; S, C, E : out Integer) is
   begin
      case D is
         when 1 => S := 0; C := 2; E := 10;
         when 2 => S := 10; C := 0; E := 4;
         when 3 => S := 0; C := 10; E := 2;
         when 4 => S := 4; C := 2; E := 6;
         when 5 => S := 0; C := 8; E := 2;
         when 6 => S := 8; C := 2; E := 2;
         when 7 => S := 2; C := 8; E := 2;
         when 8 => S := 0; C := 6; E := 4;
         when 9 => S := 4; C := 4; E := 6;
         when 10 => S := 6; C := 4; E := 2;
         when 11 => S := 4; C := 6; E := 4;
         when 12 => S := 8; C := 2; E := 4;
      end case;
   end Bias_Of;

   procedure Blank_Field (W : in out World) is
   begin
      W.Started := False;
      W.Finished := False;
      W.Phase_Done := 0;
      W.Event_Count := 0;
      W.Closure_Kills := 0;
      W.Action_Count := 0;
      for I in W.Events'Range loop
         W.Events (I) := (others => <>);
      end loop;
      for I in W.Actions'Range loop
         W.Actions (I) := (others => <>);
      end loop;
      for D in Day_Id loop
         W.Fallen_N (D) := 0;
         for K in 1 .. Max_Fallen loop
            W.Fallen (D, K) := 0;
         end loop;
      end loop;
      for P in Phase_Id loop
         W.Sponsors (P) := 0;
      end loop;
   end Blank_Field;

   procedure Fill (W : in out World; Seed : Interfaces.Unsigned_32) is
      Bs, Bc, Be : Integer;
      Raw        : Integer;
      Guard      : Natural;
   begin
      if Seed = 0 then
         W.Seed := 1;
      else
         W.Seed := Seed;
      end if;
      W.Rng := W.Seed;
      Blank_Field (W);
      for T in Tribute_Id loop
         declare
            D      : constant District_Id := (T - 1) / 2 + 1;
            F_Buf  : String (1 .. 8);
            L_Buf  : String (1 .. 8);
            F_Len  : Natural;
            L_Len  : Natural;
            Fi, La : Positive;
            Dup    : Boolean;
         begin
            Bias_Of (D, Bs, Bc, Be);
            Guard := 0;
            loop
               Fi := 1 + Rand (W, Names.First_Count);
               La := 1 + Rand (W, Names.Last_Count);
               Names.First_Of (Fi, F_Buf, F_Len);
               Names.Last_Of (La, L_Buf, L_Len);
               Compose (W.Tributes (T).Name, W.Tributes (T).Name_Len,
                        F_Buf (1 .. F_Len), L_Buf (1 .. L_Len));
               Dup := False;
               for P in Tribute_Id'First .. T - 1 loop
                  if Same_Name (W.Tributes (P), W.Tributes (T)) then
                     Dup := True;
                  end if;
               end loop;
               Guard := Guard + 1;
               exit when not Dup or else Guard = 12;
            end loop;
            Raw := 32 + Rand (W, 28) + Bs;
            pragma Assert (Raw in 1 .. 100);
            W.Tributes (T).Strength := Raw;
            Raw := 32 + Rand (W, 28) + Bc;
            pragma Assert (Raw in 1 .. 100);
            W.Tributes (T).Cunning := Raw;
            Raw := 32 + Rand (W, 28) + Be;
            pragma Assert (Raw in 1 .. 100);
            W.Tributes (T).Endurance := Raw;
            W.Tributes (T).Rating :=
              (W.Tributes (T).Strength + W.Tributes (T).Cunning
               + W.Tributes (T).Endurance) / 3;
            W.Tributes (T).District := D;
            W.Tributes (T).Health := 34;
            W.Tributes (T).Alive := True;
            W.Tributes (T).Kills := 0;
            W.Tributes (T).Supplies := 0;
            W.Tributes (T).Wound := 0;
            W.Tributes (T).Ally := 0;
            W.Tributes (T).Placement := 0;
            W.Tributes (T).Death_Day := 0;
         end;
      end loop;
      W.Field_Ready := True;
      pragma Assert (Count_Alive (W) = Tribute_Count);
      Log_Seed (W, Act_Seed);
   end Fill;

   procedure Mark_Dead
     (W : in out World; Victim : Tribute_Id; Killer : Natural; Day : Day_Id) is
      Other : Natural;
      Left  : Natural;
   begin
      pragma Assert (W.Tributes (Victim).Alive);
      Other := W.Tributes (Victim).Ally;
      W.Tributes (Victim).Alive := False;
      W.Tributes (Victim).Health := 0;
      W.Tributes (Victim).Ally := 0;
      W.Tributes (Victim).Death_Day := Day;
      if Other /= 0 then
         W.Tributes (Other).Ally := 0;
      end if;
      if Killer in Tribute_Id and then Killer /= Victim
        and then W.Tributes (Killer).Alive
      then
         pragma Assert (W.Tributes (Killer).Kills < Tribute_Count);
         W.Tributes (Killer).Kills := W.Tributes (Killer).Kills + 1;
      end if;
      Left := Count_Alive (W);
      W.Tributes (Victim).Placement := Left + 1;
      pragma Assert (W.Tributes (Victim).Placement in Tribute_Id);
      pragma Assert (W.Fallen_N (Day) < Max_Fallen);
      W.Fallen_N (Day) := W.Fallen_N (Day) + 1;
      W.Fallen (Day, W.Fallen_N (Day)) := Victim;
   end Mark_Dead;

   procedure Heal (W : in out World; Who : Tribute_Id; Gain : Natural) is
   begin
      if W.Tributes (Who).Health > 100 - Gain then
         W.Tributes (Who).Health := 100;
      else
         W.Tributes (Who).Health := W.Tributes (Who).Health + Gain;
      end if;
   end Heal;

   procedure Add_Supply (W : in out World; Who : Tribute_Id; Gain : Natural) is
      Room : Natural;
   begin
      Room := 5 - W.Tributes (Who).Supplies;
      if Gain < Room then
         W.Tributes (Who).Supplies := W.Tributes (Who).Supplies + Gain;
      else
         W.Tributes (Who).Supplies := 5;
      end if;
   end Add_Supply;

   procedure Do_Rest (W : in out World; Who : Tribute_Id; Day : Day_Id; Tag : Natural) is
   begin
      Heal (W, Who, 4);
      Add_Event (W, Ev_Rest, Who, 0, Tag, Day);
   end Do_Rest;

   procedure Do_Supply (W : in out World; Day : Day_Id) is
      Who : Tribute_Id;
   begin
      if Count_Alive (W) < 1 then
         return;
      end if;
      Who := Draw_Alive (W);
      Heal (W, Who, 6);
      Add_Supply (W, Who, 1);
      Add_Event (W, Ev_Supply, Who, 0, 1, Day);
   end Do_Supply;

   procedure Do_Steal (W : in out World; Day : Day_Id) is
      Rich  : Natural := 0;
      Thief : Tribute_Id;
      N_Rich : Natural := 0;
   begin
      for T in Tribute_Id loop
         if W.Tributes (T).Alive and then W.Tributes (T).Supplies > 0 then
            N_Rich := N_Rich + 1;
         end if;
      end loop;
      if N_Rich = 0 or else Count_Alive (W) < 2 then
         if Count_Alive (W) >= 1 then
            Thief := Draw_Alive (W);
            Do_Rest (W, Thief, Day, 0);
         end if;
         return;
      end if;
      Rich := 1 + Rand (W, N_Rich);
      N_Rich := 0;
      for T in Tribute_Id loop
         if W.Tributes (T).Alive and then W.Tributes (T).Supplies > 0 then
            N_Rich := N_Rich + 1;
            if N_Rich = Rich then
               Rich := T;
               exit;
            end if;
         end if;
      end loop;
      Thief := Draw_Alive (W);
      if Thief = Rich then
         Thief := Draw_Alive (W);
      end if;
      if Thief = Rich then
         Do_Rest (W, Thief, Day, 0);
         return;
      end if;
      W.Tributes (Rich).Supplies := W.Tributes (Rich).Supplies - 1;
      Add_Supply (W, Thief, 1);
      Add_Event (W, Ev_Steal, Thief, Rich, 1, Day);
   end Do_Steal;

   procedure Roll_Score (W : in out World; Who : Tribute_Id; Total : out Natural) is
      Bonus : Natural := 0;
   begin
      if W.Tributes (Who).Ally /= 0
        and then W.Tributes (W.Tributes (Who).Ally).Alive
      then
         Bonus := 5;
      end if;
      declare
         Face : constant Natural := Rand (W, 16);
      begin
         Total := W.Tributes (Who).Strength / 4 + Face
           + W.Tributes (Who).Supplies * 3 + Bonus;
      end;
   end Roll_Score;

   procedure Apply_Damage
     (W : in out World; Attacker, Victim : Tribute_Id; Day : Day_Id;
      Dmg : Natural; Kill_Code, Wound_Code : Natural) is
   begin
      if W.Tributes (Victim).Health <= Dmg then
         Mark_Dead (W, Victim, Attacker, Day);
         Add_Event (W, Kill_Code, Attacker, Victim, 0, Day);
      else
         W.Tributes (Victim).Health := W.Tributes (Victim).Health - Dmg;
         if Dmg >= 22 and then W.Tributes (Victim).Wound < 3 then
            W.Tributes (Victim).Wound := W.Tributes (Victim).Wound + 1;
         end if;
         Add_Event (W, Wound_Code, Attacker, Victim, Dmg, Day);
      end if;
   end Apply_Damage;

   procedure Do_Fight (W : in out World; Day : Day_Id) is
      A, B          : Tribute_Id;
      Sa, Sb        : Natural;
      Margin, Dmg   : Natural;
      Winner, Loser : Tribute_Id;
   begin
      if Count_Alive (W) < 2 then
         return;
      end if;
      A := Draw_Alive (W);
      B := A;
      for Try in 1 .. 6 loop
         B := Draw_Alive (W);
         exit when B /= A and then W.Tributes (A).Ally /= B;
      end loop;
      if B = A then
         for T in Tribute_Id loop
            if T /= A and then W.Tributes (T).Alive then
               B := T;
               exit;
            end if;
         end loop;
      end if;
      pragma Assert (B /= A and then W.Tributes (B).Alive);
      Roll_Score (W, A, Sa);
      Roll_Score (W, B, Sb);
      if Sa = Sb then
         if A < B then
            Sa := Sa + 1;
         else
            Sb := Sb + 1;
         end if;
      end if;
      if Sa > Sb then
         Winner := A;
         Loser := B;
         Margin := Sa - Sb;
      else
         Winner := B;
         Loser := A;
         Margin := Sb - Sa;
      end if;
      Dmg := 18 + Rand (W, 10);
      if W.Tributes (Loser).Health <= 22 or else W.Tributes (Loser).Wound > 0 then
         Dmg := Dmg + 18;
      end if;
      if Margin > 6 then
         Dmg := Dmg + 4;
      end if;
      Apply_Damage (W, Winner, Loser, Day, Dmg, Ev_Fight_Kill, Ev_Fight_Wound);
   end Do_Fight;

   procedure Do_Hazard (W : in out World; Day : Day_Id; Pressure : Natural) is
      Who   : Tribute_Id;
      Kind  : Natural;
      Check : Natural;
      Need  : Natural;
      Dmg   : Natural;
   begin
      if Count_Alive (W) < 1 then
         return;
      end if;
      Who := Draw_Alive (W);
      Kind := 1 + Rand (W, 6);
      declare
         Face : constant Natural := Rand (W, 12);
      begin
         Check := W.Tributes (Who).Endurance / 4
           + W.Tributes (Who).Supplies * 3 + Face;
      end;
      Need := 16 + Pressure / 5;
      if Check >= Need then
         Do_Rest (W, Who, Day, Kind);
         return;
      end if;
      Dmg := 16 + Rand (W, 14);
      if W.Tributes (Who).Health <= Dmg then
         Mark_Dead (W, Who, 0, Day);
         Add_Event (W, Ev_Hazard_Kill, Who, 0, Kind, Day);
      else
         W.Tributes (Who).Health := W.Tributes (Who).Health - Dmg;
         if W.Tributes (Who).Wound < 3 then
            W.Tributes (Who).Wound := W.Tributes (Who).Wound + 1;
         end if;
         Add_Event (W, Ev_Hazard_Wound, Who, Dmg, Kind, Day);
      end if;
   end Do_Hazard;

   procedure Do_Alliance (W : in out World; Day : Day_Id) is
      Free : Natural := 0;
      A, B : Tribute_Id;
      Slot : Natural;
   begin
      for T in Tribute_Id loop
         if W.Tributes (T).Alive and then W.Tributes (T).Ally = 0 then
            Free := Free + 1;
         end if;
      end loop;
      if Free < 2 then
         if Count_Alive (W) >= 1 then
            A := Draw_Alive (W);
            Do_Rest (W, A, Day, 0);
         end if;
         return;
      end if;
      Slot := 1 + Rand (W, Free);
      Free := 0;
      A := Tribute_Id'First;
      for T in Tribute_Id loop
         if W.Tributes (T).Alive and then W.Tributes (T).Ally = 0 then
            Free := Free + 1;
            if Free = Slot then
               A := T;
               exit;
            end if;
         end if;
      end loop;
      Free := 0;
      for T in Tribute_Id loop
         if T /= A and then W.Tributes (T).Alive and then W.Tributes (T).Ally = 0 then
            Free := Free + 1;
         end if;
      end loop;
      pragma Assert (Free >= 1);
      Slot := 1 + Rand (W, Free);
      Free := 0;
      B := A;
      for T in Tribute_Id loop
         if T /= A and then W.Tributes (T).Alive and then W.Tributes (T).Ally = 0 then
            Free := Free + 1;
            if Free = Slot then
               B := T;
               exit;
            end if;
         end if;
      end loop;
      pragma Assert (B /= A);
      W.Tributes (A).Ally := B;
      W.Tributes (B).Ally := A;
      Add_Event (W, Ev_Alliance, A, B, 0, Day);
   end Do_Alliance;

   procedure Do_Betray (W : in out World; Day : Day_Id) is
      A, B       : Natural := 0;
      Betrayer   : Tribute_Id;
      Victim     : Tribute_Id;
      Dmg        : Natural;
      Seen       : Natural := 0;
      Pick       : Natural;
   begin
      for T in Tribute_Id loop
         if W.Tributes (T).Alive and then W.Tributes (T).Ally /= 0
           and then T < W.Tributes (T).Ally
           and then W.Tributes (W.Tributes (T).Ally).Alive
         then
            Seen := Seen + 1;
         end if;
      end loop;
      if Seen = 0 then
         Do_Fight (W, Day);
         return;
      end if;
      Pick := 1 + Rand (W, Seen);
      Seen := 0;
      for T in Tribute_Id loop
         if W.Tributes (T).Alive and then W.Tributes (T).Ally /= 0
           and then T < W.Tributes (T).Ally
           and then W.Tributes (W.Tributes (T).Ally).Alive
         then
            Seen := Seen + 1;
            if Seen = Pick then
               A := T;
               B := W.Tributes (T).Ally;
               exit;
            end if;
         end if;
      end loop;
      pragma Assert (A in Tribute_Id and then B in Tribute_Id);
      if W.Tributes (A).Cunning > W.Tributes (B).Cunning
        or else (W.Tributes (A).Cunning = W.Tributes (B).Cunning and then A < B)
      then
         Betrayer := A;
         Victim := B;
      else
         Betrayer := B;
         Victim := A;
      end if;
      W.Tributes (Betrayer).Ally := 0;
      W.Tributes (Victim).Ally := 0;
      Dmg := 20 + Rand (W, 12);
      if W.Tributes (Victim).Wound > 0 or else W.Tributes (Victim).Health <= 26 then
         Dmg := Dmg + 12;
      end if;
      Apply_Damage (W, Betrayer, Victim, Day, Dmg, Ev_Betray, Ev_Betray);
   end Do_Betray;

   procedure Resolve
     (W : in out World; Day : Day_Id; Night : Boolean; Pressure : Natural) is
      Cut : Natural := 52;
      R   : Natural;
   begin
      if Day = 1 and then not Night then
         Cut := 64;
      end if;
      if Night then
         Cut := Cut + 8;
      end if;
      if Day >= 4 then
         Cut := Cut + (Day - 3) * 4;
      end if;
      if Count_Alive (W) <= 6 then
         Cut := Cut + 10;
      end if;
      if Cut > 86 then
         Cut := 86;
      end if;
      R := Rand (W, 100);
      if R < Cut then
         Do_Fight (W, Day);
      elsif R < Cut + 14 then
         Do_Hazard (W, Day, Pressure);
      elsif R < Cut + 24 then
         Do_Supply (W, Day);
      elsif not Night and then R < Cut + 36 then
         Do_Alliance (W, Day);
      elsif Night and then R < Cut + 36 then
         Do_Betray (W, Day);
      elsif R < Cut + 44 then
         Do_Steal (W, Day);
      elsif Count_Alive (W) >= 1 then
         declare
            Who : constant Tribute_Id := Draw_Alive (W);
         begin
            Do_Rest (W, Who, Day, 0);
         end;
      end if;
   end Resolve;

   procedure Close_One (W : in out World; Day : Day_Id) is
      Pick  : Tribute_Id := Tribute_Id'First;
      Found : Boolean := False;
   begin
      for T in Tribute_Id loop
         if W.Tributes (T).Alive then
            if not Found
              or else W.Tributes (T).Health < W.Tributes (Pick).Health
              or else (W.Tributes (T).Health = W.Tributes (Pick).Health
                       and then W.Tributes (T).Rating < W.Tributes (Pick).Rating)
              or else (W.Tributes (T).Health = W.Tributes (Pick).Health
                       and then W.Tributes (T).Rating = W.Tributes (Pick).Rating
                       and then T > Pick)
            then
               Pick := T;
               Found := True;
            end if;
         end if;
      end loop;
      pragma Assert (Found);
      pragma Assert (W.Closure_Kills < Tribute_Count);
      W.Closure_Kills := W.Closure_Kills + 1;
      Mark_Dead (W, Pick, 0, Day);
      Add_Event (W, Ev_Close, Pick, 0, 0, Day);
   end Close_One;

   procedure Push_Notable (W : in out World; Slot : in out Natural; Code : Natural) is
   begin
      if Slot >= 4 then
         return;
      end if;
      for I in 1 .. Slot loop
         if W.History (W.History_Count).Notable (I) = Code then
            return;
         end if;
      end loop;
      -- History_Count is the slot we are filling, already incremented.
      Slot := Slot + 1;
      W.History (W.History_Count).Notable (Slot) := Code;
   end Push_Notable;

   procedure Record_Career (W : in out World; Winner : Tribute_Id) is
      H    : History_Rec;
      V    : Victor;
      Best : Integer;
      Slot : Natural := 0;
   begin
      for D in District_Id loop
         W.Districts (D).Seasons := W.Districts (D).Seasons + 1;
         Best := 0;
         for T in Tribute_Id loop
            if W.Tributes (T).District = D and then W.Tributes (T).Kills > Best then
               Best := W.Tributes (T).Kills;
            end if;
         end loop;
         if Best > W.Districts (D).Best_Kills then
            W.Districts (D).Best_Kills := Best;
         end if;
      end loop;
      W.Districts (W.Tributes (Winner).District).Wins :=
        W.Districts (W.Tributes (Winner).District).Wins + 1;

      V.Used := True;
      V.Name := W.Tributes (Winner).Name;
      V.Name_Len := W.Tributes (Winner).Name_Len;
      V.District := W.Tributes (Winner).District;
      V.Season := W.Season;
      V.Kills := W.Tributes (Winner).Kills;
      V.Rating := W.Tributes (Winner).Rating;
      if W.Victor_Count < Max_Victors then
         W.Victor_Count := W.Victor_Count + 1;
         W.Victors (W.Victor_Count) := V;
      else
         for I in 1 .. Max_Victors - 1 loop
            W.Victors (I) := W.Victors (I + 1);
         end loop;
         W.Victors (Max_Victors) := V;
      end if;

      H.Used := True;
      H.Season := W.Season;
      H.District := W.Tributes (Winner).District;
      H.Kills := W.Tributes (Winner).Kills;
      H.Rating := W.Tributes (Winner).Rating;
      H.Seed := W.Seed;
      H.Name := W.Tributes (Winner).Name;
      H.Name_Len := W.Tributes (Winner).Name_Len;
      H.Sponsors := W.Sponsors;
      if W.History_Count < Max_History then
         W.History_Count := W.History_Count + 1;
         W.History (W.History_Count) := H;
      else
         for I in 1 .. Max_History - 1 loop
            W.History (I) := W.History (I + 1);
         end loop;
         W.History (Max_History) := H;
      end if;
      for I in 1 .. W.Event_Count loop
         if W.Events (I).Code = Ev_Fight_Kill
           or else W.Events (I).Code = Ev_Alliance
           or else W.Events (I).Code = Ev_Hazard_Kill
           or else W.Events (I).Code = Ev_Betray
         then
            Push_Notable (W, Slot, W.Events (I).Code);
         end if;
      end loop;
   end Record_Career;

   function Payout (Stake, Odds_M : Natural) return Natural is
      Hi : constant Natural := Stake / 1000;
      Lo : constant Natural := Stake mod 1000;
   begin
      pragma Assert (Odds_M <= Odds_Max);
      pragma Assert (Hi <= 1_000);
      return Hi * Odds_M + (Lo * Odds_M) / 1000;
   end Payout;

   procedure Settle (W : in out World; Winner : Tribute_Id) is
      Pay : Natural;
      Won : Boolean;
      Who : Tribute_Id;
      Died : Natural;
   begin
      for I in 1 .. W.Bet_Count loop
         if W.Bets (I).Used and then W.Bets (I).Open then
            pragma Assert (W.Bets (I).Season = W.Season);
            Who := W.Bets (I).Tribute;
            if W.Bets (I).Market = Market_Win then
               Won := Who = Winner;
            elsif W.Bets (I).Market = Market_Top3 then
               Won := W.Tributes (Who).Placement in 1 .. 3;
            else
               Died := W.Tributes (Who).Death_Day;
               Won := Died = 0 or else Died > W.Bets (I).Day;
            end if;
            Pay := Payout (W.Bets (I).Stake, W.Bets (I).Odds);
            pragma Assert (Pay <= W.Reserved);
            if Won then
               pragma Assert (W.Points <= Point_Cap - Pay);
               W.Points := W.Points + Pay;
            end if;
            W.Reserved := W.Reserved - Pay;
            W.Bets (I).Open := False;
            W.Bets (I).Won := Won;
            pragma Assert (W.Open_Bets > 0);
            W.Open_Bets := W.Open_Bets - 1;
         end if;
      end loop;
      pragma Assert (W.Open_Bets = 0);
      pragma Assert (W.Reserved = 0);
   end Settle;

   procedure Crown (W : in out World; Day : Day_Id) is
      Winner : Natural := 0;
      Seen   : array (Tribute_Id) of Boolean := [others => False];
   begin
      pragma Assert (Count_Alive (W) = 1);
      for T in Tribute_Id loop
         if W.Tributes (T).Alive then
            Winner := T;
            W.Tributes (T).Placement := 1;
         end if;
      end loop;
      pragma Assert (Winner in Tribute_Id);
      Add_Event (W, Ev_Winner, Winner, W.Tributes (Winner).District,
                 W.Tributes (Winner).Kills, Day);
      for T in Tribute_Id loop
         pragma Assert (W.Tributes (T).Placement in Tribute_Id);
         pragma Assert (not Seen (W.Tributes (T).Placement));
         Seen (W.Tributes (T).Placement) := True;
      end loop;
      W.Finished := True;
      Record_Career (W, Winner);
      Settle (W, Winner);
   end Crown;

   procedure Apply_Sponsor (W : in out World; Who : Tribute_Id; Day : Day_Id) is
   begin
      if not W.Tributes (Who).Alive then
         return;
      end if;
      Heal (W, Who, 20);
      Add_Supply (W, Who, 2);
      if W.Tributes (Who).Wound > 0 then
         W.Tributes (Who).Wound := W.Tributes (Who).Wound - 1;
      end if;
      Add_Event (W, Ev_Sponsor, Who, 0, 2, Day);
   end Apply_Sponsor;

   procedure Step (W : in out World) is
      Next     : constant Positive := W.Phase_Done + 1;
      Day      : Day_Id;
      Night    : Boolean;
      Pressure : Natural;
      Bursts   : Natural;
   begin
      pragma Assert (Next <= Max_Phases);
      Day := (Next + 1) / 2;
      Night := Next mod 2 = 0;
      if W.Sponsors (Next) /= 0 then
         Apply_Sponsor (W, W.Sponsors (Next), Day);
      end if;
      if Night then
         Add_Event (W, Ev_Night, Day, 0, 0, Day);
      else
         Add_Event (W, Ev_Dawn, Day, 0, 0, Day);
      end if;
      if Day = 1 and then not Night then
         Add_Event (W, Ev_Opening, Day, 0, 0, Day);
         for K in 1 .. 4 loop
            exit when Count_Alive (W) < 2;
            Do_Fight (W, Day);
         end loop;
         if Count_Alive (W) >= 1 then
            Do_Supply (W, Day);
         end if;
      end if;
      Pressure := 0;
      if Day >= 5 then
         Pressure := (Day - 4) * 8;
      end if;
      if Count_Alive (W) <= 4 then
         Pressure := Pressure + 10;
      end if;
      Bursts := 5 + Rand (W, 2);
      for K in 1 .. Bursts loop
         exit when Count_Alive (W) <= 1;
         Resolve (W, Day, Night, Pressure);
      end loop;
      if Night then
         Add_Event (W, Ev_Recap, Day, 0, W.Fallen_N (Day), Day);
      end if;
      if Count_Alive (W) <= 1 then
         Crown (W, Day);
      elsif Next = Max_Phases then
         while Count_Alive (W) > 1 loop
            Close_One (W, Day);
         end loop;
         Crown (W, Day);
      end if;
      W.Phase_Done := Next;
      Log (W, Act_Step, Next, Day, Count_Alive (W));
   end Step;

   procedure Advance_Season (W : in out World) is
   begin
      pragma Assert (W.Season < Season_Count'Last);
      pragma Assert (W.Open_Bets = 0 and then W.Reserved = 0);
      W.Season := W.Season + 1;
      if W.Points < Stipend_Below then
         pragma Assert (W.Points <= Point_Cap - Stipend_Amount);
         W.Points := W.Points + Stipend_Amount;
      end if;
   end Advance_Season;

   procedure Init (W : out World) is
   begin
      W := (others => <>);
      W.Points := Starting_Points;
      W.Season := 1;
      W.Seed := 1;
      W.Rng := 1;
   end Init;

   procedure Set_Seed
     (W : in out World; Seed : Interfaces.Unsigned_32; Code : out Integer) is
   begin
      if W.Started and then not W.Finished then
         Code := Err_State;
         return;
      end if;
      if W.Open_Bets /= 0 then
         Code := Err_State;
         return;
      end if;
      if W.Finished then
         Advance_Season (W);
      end if;
      Fill (W, Seed);
      Code := Ok;
   end Set_Seed;

   procedure Reroll (W : in out World; Code : out Integer) is
      Mixed : Interfaces.Unsigned_32;
   begin
      if not W.Field_Ready or else W.Started or else W.Open_Bets /= 0 then
         Code := Err_State;
         return;
      end if;
      if W.Points < Reroll_Cost then
         Code := Err_Points;
         return;
      end if;
      pragma Assert (W.Reroll_Count < 100_000);
      W.Points := W.Points - Reroll_Cost;
      W.Reroll_Count := W.Reroll_Count + 1;
      Mixed := Mix (W.Seed, Interfaces.Unsigned_32 (W.Reroll_Count));
      Fill (W, Mixed);
      -- Fill logs Act_Seed. Replace that entry's code with Act_Reroll.
      pragma Assert (W.Action_Count >= 1);
      W.Actions (W.Action_Count).Code := Act_Reroll;
      Code := Ok;
   end Reroll;

   procedure Begin_Games (W : in out World; Code : out Integer) is
   begin
      if not W.Field_Ready or else W.Started or else W.Finished then
         Code := Err_State;
         return;
      end if;
      W.Started := True;
      Log (W, Act_Begin, W.Season, 0, 0);
      Code := Ok;
   end Begin_Games;

   procedure Sponsor
     (W : in out World; Who : Tribute_Id; Code : out Integer) is
      Next : Natural;
   begin
      if not W.Started or else W.Finished then
         Code := Err_State;
         return;
      end if;
      if not W.Tributes (Who).Alive then
         Code := Err_Index;
         return;
      end if;
      if W.Points < Sponsor_Cost then
         Code := Err_Points;
         return;
      end if;
      Next := W.Phase_Done + 1;
      if Next > Max_Phases or else W.Sponsors (Next) /= 0 then
         Code := Err_State;
         return;
      end if;
      W.Points := W.Points - Sponsor_Cost;
      W.Sponsors (Next) := Who;
      Log (W, Act_Sponsor, Who, Next, Sponsor_Cost);
      Code := Ok;
   end Sponsor;

   function Odds
     (W : World; Who : Tribute_Id; Market : Integer; Day : Integer)
      return Natural
   is
      Total  : Natural := 0;
      Weight : Natural;
      Pwin   : Natural;
      Ptop   : Natural;
      Surv   : Natural;
      Risk   : Integer;
      Raw    : Natural;
   begin
      for T in Tribute_Id loop
         if W.Tributes (T).Alive then
            Total := Total + W.Tributes (T).Rating;
         end if;
      end loop;
      if Total = 0 then
         Total := 1;
      end if;
      Weight := W.Tributes (Who).Rating;
      if Market = Market_Win then
         Raw := Total * 900 / Weight;
      elsif Market = Market_Top3 then
         Pwin := Weight * 1000 / Total;
         Ptop := Pwin * 5 / 2;
         if Ptop > 750 then
            Ptop := 750;
         elsif Ptop < 40 then
            Ptop := 40;
         end if;
         Raw := 900 * 1000 / Ptop;
      else
         Surv := 1000;
         for I in 1 .. Day loop
            Risk := 220 - W.Tributes (Who).Endurance + I * 12;
            if Risk < 40 then
               Risk := 40;
            elsif Risk > 450 then
               Risk := 450;
            end if;
            Surv := Surv * (1000 - Risk) / 1000;
            if Surv < 30 then
               Surv := 30;
            end if;
         end loop;
         Raw := 900 * 1000 / Surv;
      end if;
      if Raw < Odds_Min then
         Raw := Odds_Min;
      elsif Raw > Odds_Max then
         Raw := Odds_Max;
      end if;
      return Raw;
   end Odds;

   procedure Place_Bet
     (W      : in out World;
      Who    : Tribute_Id;
      Market : Integer;
      Day    : Integer;
      Stake  : Integer;
      Code   : out Integer) is
      Quoted : Natural;
      Pay    : Natural;
      Slot   : Natural := 0;
      Store_Day : Natural := 0;
   begin
      if not W.Field_Ready or else W.Started or else W.Finished then
         Code := Err_State;
         return;
      end if;
      if not W.Tributes (Who).Alive then
         Code := Err_Index;
         return;
      end if;
      if Market not in Market_Win .. Market_Survive then
         Code := Err_Bet;
         return;
      end if;
      if Market = Market_Survive then
         if Day not in Day_Id then
            Code := Err_Bet;
            return;
         end if;
         Store_Day := Day;
      end if;
      if Stake < Min_Stake or else Stake > W.Points then
         Code := Err_Points;
         return;
      end if;
      if W.Open_Bets = Max_Open then
         Code := Err_Bet;
         return;
      end if;
      Quoted := Odds (W, Who, Market, (if Market = Market_Survive then Day else 1));
      pragma Assert (Quoted in Odds_Min .. Odds_Max);
      Pay := Payout (Stake, Quoted);
      if Pay > Point_Cap
        or else Natural (W.Points) - Stake + Natural (W.Reserved) + Pay > Point_Cap
      then
         Code := Err_Bet;
         return;
      end if;
      if W.Bet_Count < Max_Bets then
         W.Bet_Count := W.Bet_Count + 1;
         Slot := W.Bet_Count;
      else
         for I in 1 .. Max_Bets loop
            if W.Bets (I).Used and then not W.Bets (I).Open then
               Slot := I;
               exit;
            end if;
         end loop;
      end if;
      if Slot = 0 then
         Code := Err_Bet;
         return;
      end if;
      W.Points := W.Points - Stake;
      W.Reserved := W.Reserved + Pay;
      W.Open_Bets := W.Open_Bets + 1;
      W.Bets (Slot) :=
        (Used => True, Open => True, Season => W.Season, Tribute => Who,
         Market => Market, Day => Store_Day, Stake => Stake, Odds => Quoted,
         Won => False, Name => W.Tributes (Who).Name,
         Name_Len => W.Tributes (Who).Name_Len);
      Log (W, Act_Bet, Who, Market, Stake);
      Code := Ok;
   end Place_Bet;

   procedure Run_Day (W : in out World) is
      Goal : Integer;
   begin
      if not W.Started or else W.Finished then
         return;
      end if;
      if W.Phase_Done mod 2 = 0 then
         Goal := W.Phase_Done + 2;
      else
         Goal := W.Phase_Done + 1;
      end if;
      if Goal > Max_Phases then
         Goal := Max_Phases;
      end if;
      while not W.Finished and then W.Phase_Done < Goal loop
         Step (W);
      end loop;
   end Run_Day;

   procedure Run_All (W : in out World) is
      Old : Integer;
   begin
      if not W.Started or else W.Finished then
         return;
      end if;
      while not W.Finished loop
         Old := W.Phase_Done;
         Step (W);
         pragma Assert (W.Finished or else W.Phase_Done > Old);
      end loop;
   end Run_All;

   procedure Mix_Hash (H : in out Interfaces.Unsigned_32; V : Interfaces.Unsigned_32) is
   begin
      H := H xor V;
      H := H * 16#0100_0193#;
   end Mix_Hash;

   procedure Mix_Nat (H : in out Interfaces.Unsigned_32; V : Natural) is
   begin
      Mix_Hash (H, Interfaces.Unsigned_32 (V));
   end Mix_Nat;

   procedure Mix_Name
     (H : in out Interfaces.Unsigned_32; Name : String; Len : Natural) is
   begin
      Mix_Nat (H, Len);
      for I in 1 .. Len loop
         Mix_Nat (H, Character'Pos (Name (I)));
      end loop;
   end Mix_Name;

   function Sim_Hash (W : World) return Interfaces.Unsigned_32 is
      H : Interfaces.Unsigned_32 := 16#811C_9DC5#;
   begin
      Mix_Hash (H, W.Seed);
      Mix_Hash (H, W.Rng);
      Mix_Nat (H, W.Phase_Done);
      Mix_Nat (H, (if W.Finished then 1 else 0));
      Mix_Nat (H, W.Closure_Kills);
      Mix_Nat (H, W.Event_Count);
      for T in Tribute_Id loop
         Mix_Name (H, W.Tributes (T).Name, W.Tributes (T).Name_Len);
         Mix_Nat (H, W.Tributes (T).District);
         Mix_Nat (H, W.Tributes (T).Strength);
         Mix_Nat (H, W.Tributes (T).Cunning);
         Mix_Nat (H, W.Tributes (T).Endurance);
         Mix_Nat (H, W.Tributes (T).Rating);
         Mix_Nat (H, W.Tributes (T).Health);
         Mix_Nat (H, (if W.Tributes (T).Alive then 1 else 0));
         Mix_Nat (H, W.Tributes (T).Kills);
         Mix_Nat (H, W.Tributes (T).Supplies);
         Mix_Nat (H, W.Tributes (T).Wound);
         Mix_Nat (H, W.Tributes (T).Ally);
         Mix_Nat (H, W.Tributes (T).Placement);
         Mix_Nat (H, W.Tributes (T).Death_Day);
      end loop;
      for I in 1 .. W.Event_Count loop
         Mix_Nat (H, W.Events (I).Code);
         Mix_Nat (H, W.Events (I).A);
         Mix_Nat (H, W.Events (I).B);
         Mix_Nat (H, W.Events (I).N);
         Mix_Nat (H, W.Events (I).Day);
      end loop;
      for P in Phase_Id loop
         Mix_Nat (H, W.Sponsors (P));
      end loop;
      return H;
   end Sim_Hash;

   function State_Hash (W : World) return Interfaces.Unsigned_32 is
      H : Interfaces.Unsigned_32 := Sim_Hash (W);
   begin
      Mix_Nat (H, W.Points);
      Mix_Nat (H, W.Reserved);
      Mix_Nat (H, W.Season);
      Mix_Nat (H, W.Reroll_Count);
      Mix_Nat (H, (if W.Field_Ready then 1 else 0));
      Mix_Nat (H, (if W.Started then 1 else 0));
      Mix_Nat (H, W.Open_Bets);
      Mix_Nat (H, W.History_Count);
      Mix_Nat (H, W.Victor_Count);
      Mix_Nat (H, W.Bet_Count);
      for D in District_Id loop
         Mix_Nat (H, W.Districts (D).Wins);
         Mix_Nat (H, W.Districts (D).Best_Kills);
         Mix_Nat (H, W.Districts (D).Seasons);
      end loop;
      for I in 1 .. W.History_Count loop
         Mix_Nat (H, W.History (I).Season);
         Mix_Nat (H, W.History (I).District);
         Mix_Nat (H, W.History (I).Kills);
         Mix_Hash (H, W.History (I).Seed);
         Mix_Name (H, W.History (I).Name, W.History (I).Name_Len);
      end loop;
      for I in 1 .. W.Victor_Count loop
         Mix_Name (H, W.Victors (I).Name, W.Victors (I).Name_Len);
         Mix_Nat (H, W.Victors (I).Season);
         Mix_Nat (H, W.Victors (I).Kills);
      end loop;
      for I in 1 .. W.Bet_Count loop
         Mix_Nat (H, (if W.Bets (I).Open then 1 else 0));
         Mix_Nat (H, (if W.Bets (I).Won then 1 else 0));
         Mix_Nat (H, W.Bets (I).Tribute);
         Mix_Nat (H, W.Bets (I).Market);
         Mix_Nat (H, W.Bets (I).Stake);
         Mix_Nat (H, W.Bets (I).Odds);
      end loop;
      return H;
   end State_Hash;

   procedure District_Label
     (D : District_Id; Text : out String; Len : out Natural) is
   begin
      Names.District_Of (D, Text, Len);
   end District_Label;

   procedure Replay
     (Source : World; Index : Positive; View : out World; Code : out Integer) is
   begin
      Init (View);
      if Index > Source.History_Count or else not Source.History (Index).Used then
         Code := Err_Index;
         return;
      end if;
      Fill (View, Source.History (Index).Seed);
      View.Sponsors := Source.History (Index).Sponsors;
      View.Started := True;
      Run_All (View);
      Code := Ok;
   end Replay;

end Arena.Engine;
