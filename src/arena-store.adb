with Interfaces;

package body Arena.Store is

   use type Interfaces.Unsigned_32;

   procedure Export (W : World; Buf : out Save_Buffer; Len : out Natural) is
      use Interfaces;
      Pos : Natural := 1;

      procedure U8 (V : Natural) is
      begin
         pragma Assert (V <= 255);
         pragma Assert (Pos <= Save_Max);
         Buf (Pos) := Unsigned_8 (V);
         Pos := Pos + 1;
      end U8;

      procedure U32 (V : Unsigned_32) is
      begin
         U8 (Natural (Shift_Right (V, 24) and 16#FF#));
         U8 (Natural (Shift_Right (V, 16) and 16#FF#));
         U8 (Natural (Shift_Right (V, 8) and 16#FF#));
         U8 (Natural (V and 16#FF#));
      end U32;

      procedure U32N (V : Natural) is
      begin
         U32 (Unsigned_32 (V));
      end U32N;

      procedure Put_Name (Name : String; Name_Len : Natural) is
      begin
         pragma Assert (Name'Length = Name_Max);
         pragma Assert (Name_Len <= Name_Max);
         for I in 1 .. Name_Max loop
            U8 (Character'Pos (Name (I)));
         end loop;
         U8 (Name_Len);
      end Put_Name;

      Sum : Unsigned_32;
   begin
      U8 (Character'Pos ('L'));
      U8 (Character'Pos ('C'));
      U8 (Character'Pos ('U'));
      U8 (Character'Pos ('L'));
      U8 (1);
      U32N (W.Points);
      U32N (W.Reserved);
      U32N (W.Season);
      U32 (W.Seed);
      U32 (W.Rng);
      U32N (W.Reroll_Count);
      U8 ((if W.Field_Ready then 1 else 0));
      U8 ((if W.Started then 1 else 0));
      U8 ((if W.Finished then 1 else 0));
      U8 (W.Phase_Done);
      U8 (W.Event_Count);
      U8 (W.Closure_Kills);
      U8 (W.Open_Bets);
      U8 (W.Bet_Count);
      U8 (W.History_Count);
      U8 (W.Victor_Count);
      U8 (W.Action_Count);
      for T in Tribute_Id loop
         Put_Name (W.Tributes (T).Name, W.Tributes (T).Name_Len);
         U8 (W.Tributes (T).District);
         U8 (W.Tributes (T).Strength);
         U8 (W.Tributes (T).Cunning);
         U8 (W.Tributes (T).Endurance);
         U8 (W.Tributes (T).Rating);
         U8 (W.Tributes (T).Health);
         U8 ((if W.Tributes (T).Alive then 1 else 0));
         U8 (W.Tributes (T).Kills);
         U8 (W.Tributes (T).Supplies);
         U8 (W.Tributes (T).Wound);
         U8 (W.Tributes (T).Ally);
         U8 (W.Tributes (T).Placement);
         U8 (W.Tributes (T).Death_Day);
      end loop;
      for I in 1 .. Max_Events loop
         U8 (W.Events (I).Code);
         U8 (W.Events (I).A);
         U8 (W.Events (I).B);
         U8 (W.Events (I).N);
         U8 (W.Events (I).Day);
      end loop;
      for D in Day_Id loop
         U8 (W.Fallen_N (D));
         for K in 1 .. Max_Fallen loop
            U8 (W.Fallen (D, K));
         end loop;
      end loop;
      for P in Phase_Id loop
         U8 (W.Sponsors (P));
      end loop;
      for D in District_Id loop
         U32N (W.Districts (D).Wins);
         U8 (W.Districts (D).Best_Kills);
         U32N (W.Districts (D).Seasons);
      end loop;
      for I in 1 .. Max_Victors loop
         U8 ((if W.Victors (I).Used then 1 else 0));
         Put_Name (W.Victors (I).Name, W.Victors (I).Name_Len);
         U8 (W.Victors (I).District);
         U32N (W.Victors (I).Season);
         U8 (W.Victors (I).Kills);
         U8 (W.Victors (I).Rating);
      end loop;
      for I in 1 .. Max_History loop
         U8 ((if W.History (I).Used then 1 else 0));
         U32N (W.History (I).Season);
         U8 (W.History (I).District);
         U8 (W.History (I).Kills);
         U8 (W.History (I).Rating);
         U32 (W.History (I).Seed);
         Put_Name (W.History (I).Name, W.History (I).Name_Len);
         for N in 1 .. 4 loop
            U8 (W.History (I).Notable (N));
         end loop;
         for P in Phase_Id loop
            U8 (W.History (I).Sponsors (P));
         end loop;
      end loop;
      for I in 1 .. Max_Bets loop
         U8 ((if W.Bets (I).Used then 1 else 0));
         U8 ((if W.Bets (I).Open then 1 else 0));
         U32N (W.Bets (I).Season);
         U8 (W.Bets (I).Tribute);
         U8 (W.Bets (I).Market);
         U8 (W.Bets (I).Day);
         U32N (W.Bets (I).Stake);
         U32N (W.Bets (I).Odds);
         U8 ((if W.Bets (I).Won then 1 else 0));
         Put_Name (W.Bets (I).Name, W.Bets (I).Name_Len);
      end loop;
      for I in 1 .. Max_Actions loop
         U8 (W.Actions (I).Code);
         U32N (W.Actions (I).A);
         U32N (W.Actions (I).B);
         U32N (W.Actions (I).N);
      end loop;
      Sum := 16#811C_9DC5#;
      for I in 1 .. Pos - 1 loop
         Sum := Sum xor Unsigned_32 (Buf (I));
         Sum := Sum * 16#0100_0193#;
      end loop;
      U32 (Sum);
      Len := Pos - 1;
   end Export;

   procedure Import
     (W : in out World; Buf : Save_Buffer; Len : Natural; OK : out Boolean)
   is
      use Interfaces;
      Pos  : Natural := 1;
      Good : Boolean := True;
      T    : World;

      procedure Fail is
      begin
         Good := False;
      end Fail;

      function U8 return Natural is
         V : Natural;
      begin
         if not Good or else Pos > Len or else Pos > Save_Max then
            Fail;
            return 0;
         end if;
         V := Natural (Buf (Pos));
         Pos := Pos + 1;
         return V;
      end U8;

      function U32 return Unsigned_32 is
         A, B, C, D : Natural;
      begin
         A := U8;
         B := U8;
         C := U8;
         D := U8;
         return Shift_Left (Unsigned_32 (A), 24)
           or Shift_Left (Unsigned_32 (B), 16)
           or Shift_Left (Unsigned_32 (C), 8)
           or Unsigned_32 (D);
      end U32;

      function U32N return Natural is
         V : constant Unsigned_32 := U32;
      begin
         if V > Unsigned_32 (Natural'Last) then
            Fail;
            return 0;
         end if;
         return Natural (V);
      end U32N;

      procedure Get_Name (Name : out String; Name_Len : out Natural) is
         B : Natural;
      begin
         for I in Name'Range loop
            Name (I) := ' ';
         end loop;
         for I in 1 .. Name_Max loop
            B := U8;
            if B > 255 then
               Fail;
            else
               Name (I) := Character'Val (B);
            end if;
         end loop;
         Name_Len := U8;
         if Name_Len > Name_Max then
            Fail;
            Name_Len := 0;
         end if;
      end Get_Name;

      function Flag return Boolean is
         V : constant Natural := U8;
      begin
         if V > 1 then
            Fail;
            return False;
         end if;
         return V = 1;
      end Flag;

      Open_Seen : Natural := 0;
      Sum       : Unsigned_32;
      Got       : Unsigned_32;
      Body_End  : Natural;
   begin
      T := (others => <>);
      if U8 /= Character'Pos ('L') or else U8 /= Character'Pos ('C')
        or else U8 /= Character'Pos ('U') or else U8 /= Character'Pos ('L')
        or else U8 /= 1
      then
         Fail;
      end if;
      declare
         P : constant Natural := U32N;
         R : constant Natural := U32N;
         S : constant Natural := U32N;
      begin
         if P > Point_Cap or else R > Point_Cap
           or else S < 1 or else S > Season_Count'Last
         then
            Fail;
         else
            T.Points := P;
            T.Reserved := R;
            T.Season := S;
         end if;
      end;
      T.Seed := U32;
      T.Rng := U32;
      T.Reroll_Count := U32N;
      T.Field_Ready := Flag;
      T.Started := Flag;
      T.Finished := Flag;
      declare
         Phase : constant Natural := U8;
         Ev    : constant Natural := U8;
         Cl    : constant Natural := U8;
         Open  : constant Natural := U8;
         Bets  : constant Natural := U8;
         Hist  : constant Natural := U8;
         Vic   : constant Natural := U8;
         Acts  : constant Natural := U8;
      begin
         if Phase > Max_Phases or else Ev > Max_Events
           or else Cl > Tribute_Count or else Open > Max_Open
           or else Bets > Max_Bets or else Hist > Max_History
           or else Vic > Max_Victors or else Acts > Max_Actions
         then
            Fail;
         else
            T.Phase_Done := Phase;
            T.Event_Count := Ev;
            T.Closure_Kills := Cl;
            T.Open_Bets := Open;
            T.Bet_Count := Bets;
            T.History_Count := Hist;
            T.Victor_Count := Vic;
            T.Action_Count := Acts;
         end if;
      end;
      for Id in Tribute_Id loop
         declare
            Nm  : String (1 .. Name_Max);
            Nl  : Natural;
            D   : Natural;
            St  : Natural;
            Cu  : Natural;
            En  : Natural;
            Rt  : Natural;
            Hp  : Natural;
            Al  : Boolean;
            Ki  : Natural;
            Su  : Natural;
            Wo  : Natural;
            Ay  : Natural;
            Pl  : Natural;
            Dd  : Natural;
         begin
            Get_Name (Nm, Nl);
            D := U8;
            St := U8;
            Cu := U8;
            En := U8;
            Rt := U8;
            Hp := U8;
            Al := Flag;
            Ki := U8;
            Su := U8;
            Wo := U8;
            Ay := U8;
            Pl := U8;
            Dd := U8;
            if D not in District_Id or else St not in 1 .. 100
              or else Cu not in 1 .. 100 or else En not in 1 .. 100
              or else Rt not in 1 .. 100 or else Hp > 100
              or else Ki > Tribute_Count or else Su > 5 or else Wo > 3
              or else Ay > Tribute_Count or else Pl > Tribute_Count
              or else Dd > Max_Days
            then
               Fail;
            else
               T.Tributes (Id).Name := Nm;
               T.Tributes (Id).Name_Len := Nl;
               T.Tributes (Id).District := D;
               T.Tributes (Id).Strength := St;
               T.Tributes (Id).Cunning := Cu;
               T.Tributes (Id).Endurance := En;
               T.Tributes (Id).Rating := Rt;
               T.Tributes (Id).Health := Hp;
               T.Tributes (Id).Alive := Al;
               T.Tributes (Id).Kills := Ki;
               T.Tributes (Id).Supplies := Su;
               T.Tributes (Id).Wound := Wo;
               T.Tributes (Id).Ally := Ay;
               T.Tributes (Id).Placement := Pl;
               T.Tributes (Id).Death_Day := Dd;
            end if;
         end;
      end loop;
      for I in 1 .. Max_Events loop
         declare
            C : constant Natural := U8;
            A : constant Natural := U8;
            B : constant Natural := U8;
            N : constant Natural := U8;
            D : constant Natural := U8;
         begin
            if C not in 1 .. 16 or else D > Max_Days then
               Fail;
            else
               T.Events (I) := (Code => C, A => A, B => B, N => N, Day => D);
            end if;
         end;
      end loop;
      for D in Day_Id loop
         declare
            N : constant Natural := U8;
         begin
            if N > Max_Fallen then
               Fail;
            else
               T.Fallen_N (D) := N;
            end if;
            for K in 1 .. Max_Fallen loop
               declare
                  Id : constant Natural := U8;
               begin
                  if Id > Tribute_Count then
                     Fail;
                  else
                     T.Fallen (D, K) := Id;
                  end if;
               end;
            end loop;
         end;
      end loop;
      for P in Phase_Id loop
         declare
            S : constant Natural := U8;
         begin
            if S > Tribute_Count then
               Fail;
            else
               T.Sponsors (P) := S;
            end if;
         end;
      end loop;
      for D in District_Id loop
         declare
            Wins : constant Natural := U32N;
            Best : constant Natural := U8;
            Sea  : constant Natural := U32N;
         begin
            if Best > Tribute_Count then
               Fail;
            else
               T.Districts (D).Wins := Wins;
               T.Districts (D).Best_Kills := Best;
               T.Districts (D).Seasons := Sea;
            end if;
         end;
      end loop;
      for I in 1 .. Max_Victors loop
         declare
            Used : constant Boolean := Flag;
            Nm   : String (1 .. Name_Max);
            Nl   : Natural;
            D    : Natural;
            Sea  : Natural;
            Ki   : Natural;
            Rt   : Natural;
         begin
            Get_Name (Nm, Nl);
            D := U8;
            Sea := U32N;
            Ki := U8;
            Rt := U8;
            if D not in District_Id or else Ki > Tribute_Count
              or else Rt not in 1 .. 100
            then
               Fail;
            else
               T.Victors (I).Used := Used;
               T.Victors (I).Name := Nm;
               T.Victors (I).Name_Len := Nl;
               T.Victors (I).District := D;
               T.Victors (I).Season := Sea;
               T.Victors (I).Kills := Ki;
               T.Victors (I).Rating := Rt;
            end if;
         end;
      end loop;
      for I in 1 .. Max_History loop
         declare
            Used : constant Boolean := Flag;
            Sea  : Natural;
            D    : Natural;
            Ki   : Natural;
            Rt   : Natural;
            Seed : Unsigned_32;
            Nm   : String (1 .. Name_Max);
            Nl   : Natural;
         begin
            Sea := U32N;
            D := U8;
            Ki := U8;
            Rt := U8;
            Seed := U32;
            Get_Name (Nm, Nl);
            if D not in District_Id or else Ki > Tribute_Count
              or else Rt not in 1 .. 100
            then
               Fail;
            else
               T.History (I).Used := Used;
               T.History (I).Season := Sea;
               T.History (I).District := D;
               T.History (I).Kills := Ki;
               T.History (I).Rating := Rt;
               T.History (I).Seed := Seed;
               T.History (I).Name := Nm;
               T.History (I).Name_Len := Nl;
            end if;
            for N in 1 .. 4 loop
               declare
                  C : constant Natural := U8;
               begin
                  if C > 16 then
                     Fail;
                  else
                     T.History (I).Notable (N) := C;
                  end if;
               end;
            end loop;
            for P in Phase_Id loop
               declare
                  S : constant Natural := U8;
               begin
                  if S > Tribute_Count then
                     Fail;
                  else
                     T.History (I).Sponsors (P) := S;
                  end if;
               end;
            end loop;
         end;
      end loop;
      for I in 1 .. Max_Bets loop
         declare
            Used   : constant Boolean := Flag;
            Open   : constant Boolean := Flag;
            Sea    : Natural;
            Who    : Natural;
            Market : Natural;
            Day    : Natural;
            Stake  : Natural;
            Odds_M : Natural;
            Won    : Boolean;
            Nm     : String (1 .. Name_Max);
            Nl     : Natural;
         begin
            Sea := U32N;
            Who := U8;
            Market := U8;
            Day := U8;
            Stake := U32N;
            Odds_M := U32N;
            Won := Flag;
            Get_Name (Nm, Nl);
            if Who not in Tribute_Id or else Market not in 1 .. 3
              or else Day > Max_Days or else Stake > Point_Cap
              or else Odds_M < Odds_Min or else Odds_M > Odds_Max
            then
               Fail;
            else
               T.Bets (I) :=
                 (Used => Used, Open => Open, Season => Sea, Tribute => Who,
                  Market => Market, Day => Day, Stake => Stake, Odds => Odds_M,
                  Won => Won, Name => Nm, Name_Len => Nl);
               if Open then
                  Open_Seen := Open_Seen + 1;
               end if;
            end if;
         end;
      end loop;
      for I in 1 .. Max_Actions loop
         declare
            C : constant Natural := U8;
            A : constant Natural := U32N;
            B : constant Natural := U32N;
            N : constant Natural := U32N;
         begin
            if C > 6 then
               Fail;
            else
               T.Actions (I) := (Code => C, A => A, B => B, N => N);
            end if;
         end;
      end loop;
      if Good and then Open_Seen /= T.Open_Bets then
         Fail;
      end if;
      for Id in Tribute_Id loop
         if T.Tributes (Id).Ally /= 0 then
            declare
               Other : constant Tribute_Id := T.Tributes (Id).Ally;
            begin
               if Other = Id or else T.Tributes (Other).Ally /= Id
                 or else not T.Tributes (Id).Alive
                 or else not T.Tributes (Other).Alive
               then
                  Fail;
               end if;
            end;
         end if;
      end loop;
      Body_End := Pos - 1;
      Got := U32;
      Sum := 16#811C_9DC5#;
      if Good then
         for I in 1 .. Body_End loop
            Sum := Sum xor Unsigned_32 (Buf (I));
            Sum := Sum * 16#0100_0193#;
         end loop;
         if Sum /= Got or else Pos - 1 /= Len then
            Fail;
         end if;
      end if;
      OK := Good;
      if Good then
         W := T;
      end if;
   end Import;

end Arena.Store;
