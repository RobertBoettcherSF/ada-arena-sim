-- Invented given names, family names and district labels.

package Arena.Names is

   First_Count : constant := 40;
   Last_Count  : constant := 40;

   procedure First_Of (Index : Positive; Dest : out String; Len : out Natural)
   with Pre => Index <= First_Count and then Dest'Length >= 8;

   procedure Last_Of (Index : Positive; Dest : out String; Len : out Natural)
   with Pre => Index <= Last_Count and then Dest'Length >= 8;

   procedure District_Of
     (D : District_Id; Dest : out String; Len : out Natural)
   with Pre => Dest'Length >= 12;

end Arena.Names;
