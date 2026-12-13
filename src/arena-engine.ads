-- The Cull: field, phases, bets, career and the state hash.

with Interfaces;

package Arena.Engine is

   procedure Init (W : out World);

   procedure Set_Seed
     (W : in out World; Seed : Interfaces.Unsigned_32; Code : out Integer);

   procedure Reroll (W : in out World; Code : out Integer);

   procedure Begin_Games (W : in out World; Code : out Integer);

   procedure Sponsor
     (W : in out World; Who : Tribute_Id; Code : out Integer);

   procedure Place_Bet
     (W      : in out World;
      Who    : Tribute_Id;
      Market : Integer;
      Day    : Integer;
      Stake  : Integer;
      Code   : out Integer);

   procedure Step (W : in out World)
   with Pre => W.Started and then not W.Finished
     and then W.Phase_Done < Max_Phases;

   procedure Run_Day (W : in out World);

   procedure Run_All (W : in out World);

   function Odds
     (W : World; Who : Tribute_Id; Market : Integer; Day : Integer)
      return Natural
   with Pre => Market in Market_Win .. Market_Survive
     and then (Market /= Market_Survive or else Day in Day_Id);

   function Sim_Hash (W : World) return Interfaces.Unsigned_32;

   function State_Hash (W : World) return Interfaces.Unsigned_32;

   procedure District_Label
     (D : District_Id; Text : out String; Len : out Natural)
   with Pre => Text'Length >= 12;

   procedure Replay
     (Source : World;
      Index  : Positive;
      View   : out World;
      Code   : out Integer);

end Arena.Engine;
