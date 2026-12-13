package body Arena.Names is

   procedure Set (Dest : out String; Len : out Natural; Lit : String) is
      P : Natural := 0;
   begin
      pragma Assert (Lit'Length <= Dest'Length);
      for J in Dest'Range loop
         Dest (J) := ' ';
      end loop;
      for C of Lit loop
         P := P + 1;
         Dest (Dest'First + P - 1) := C;
      end loop;
      Len := P;
   end Set;

   procedure First_Of (Index : Positive; Dest : out String; Len : out Natural) is
   begin
      case Index is
         when 1 => Set (Dest, Len, "Mira");
         when 2 => Set (Dest, Len, "Anouk");
         when 3 => Set (Dest, Len, "Sera");
         when 4 => Set (Dest, Len, "Lotte");
         when 5 => Set (Dest, Len, "Brisa");
         when 6 => Set (Dest, Len, "Elske");
         when 7 => Set (Dest, Len, "Nadia");
         when 8 => Set (Dest, Len, "Ysolde");
         when 9 => Set (Dest, Len, "Petra");
         when 10 => Set (Dest, Len, "Cala");
         when 11 => Set (Dest, Len, "Vesper");
         when 12 => Set (Dest, Len, "Inge");
         when 13 => Set (Dest, Len, "Maren");
         when 14 => Set (Dest, Len, "Odile");
         when 15 => Set (Dest, Len, "Tessa");
         when 16 => Set (Dest, Len, "Runa");
         when 17 => Set (Dest, Len, "Liora");
         when 18 => Set (Dest, Len, "Esme");
         when 19 => Set (Dest, Len, "Freja");
         when 20 => Set (Dest, Len, "Noemi");
         when 21 => Set (Dest, Len, "Calder");
         when 22 => Set (Dest, Len, "Bram");
         when 23 => Set (Dest, Len, "Soren");
         when 24 => Set (Dest, Len, "Emil");
         when 25 => Set (Dest, Len, "Henrik");
         when 26 => Set (Dest, Len, "Paolo");
         when 27 => Set (Dest, Len, "Ivo");
         when 28 => Set (Dest, Len, "Nils");
         when 29 => Set (Dest, Len, "Ruben");
         when 30 => Set (Dest, Len, "Caspar");
         when 31 => Set (Dest, Len, "Armin");
         when 32 => Set (Dest, Len, "Lucan");
         when 33 => Set (Dest, Len, "Marek");
         when 34 => Set (Dest, Len, "Teo");
         when 35 => Set (Dest, Len, "Joren");
         when 36 => Set (Dest, Len, "Silvan");
         when 37 => Set (Dest, Len, "Odric");
         when 38 => Set (Dest, Len, "Ferran");
         when 39 => Set (Dest, Len, "Halvar");
         when 40 => Set (Dest, Len, "Quen");
         when others => Set (Dest, Len, "Quen");
      end case;
   end First_Of;

   procedure Last_Of (Index : Positive; Dest : out String; Len : out Natural) is
   begin
      case Index is
         when 1 => Set (Dest, Len, "Voss");
         when 2 => Set (Dest, Len, "Keld");
         when 3 => Set (Dest, Len, "Marrow");
         when 4 => Set (Dest, Len, "Pell");
         when 5 => Set (Dest, Len, "Solven");
         when 6 => Set (Dest, Len, "Krantz");
         when 7 => Set (Dest, Len, "Duve");
         when 8 => Set (Dest, Len, "Iban");
         when 9 => Set (Dest, Len, "Rusk");
         when 10 => Set (Dest, Len, "Quint");
         when 11 => Set (Dest, Len, "Ostler");
         when 12 => Set (Dest, Len, "Fenwick");
         when 13 => Set (Dest, Len, "Almasy");
         when 14 => Set (Dest, Len, "Corvin");
         when 15 => Set (Dest, Len, "Dalca");
         when 16 => Set (Dest, Len, "Espar");
         when 17 => Set (Dest, Len, "Fenne");
         when 18 => Set (Dest, Len, "Gault");
         when 19 => Set (Dest, Len, "Hedd");
         when 20 => Set (Dest, Len, "Iver");
         when 21 => Set (Dest, Len, "Jaska");
         when 22 => Set (Dest, Len, "Miret");
         when 23 => Set (Dest, Len, "Orlan");
         when 24 => Set (Dest, Len, "Pask");
         when 25 => Set (Dest, Len, "Rehn");
         when 26 => Set (Dest, Len, "Torve");
         when 27 => Set (Dest, Len, "Venn");
         when 28 => Set (Dest, Len, "Weck");
         when 29 => Set (Dest, Len, "Yarrow");
         when 30 => Set (Dest, Len, "Zabel");
         when 31 => Set (Dest, Len, "Cirel");
         when 32 => Set (Dest, Len, "Drost");
         when 33 => Set (Dest, Len, "Elwick");
         when 34 => Set (Dest, Len, "Fallow");
         when 35 => Set (Dest, Len, "Greve");
         when 36 => Set (Dest, Len, "Holmvik");
         when 37 => Set (Dest, Len, "Kastel");
         when 38 => Set (Dest, Len, "Lirien");
         when 39 => Set (Dest, Len, "Malden");
         when 40 => Set (Dest, Len, "Nerrick");
         when others => Set (Dest, Len, "Nerrick");
      end case;
   end Last_Of;

   procedure District_Of
     (D : District_Id; Dest : out String; Len : out Natural) is
   begin
      case D is
         when 1 => Set (Dest, Len, "Brinevane");
         when 2 => Set (Dest, Len, "Korvath");
         when 3 => Set (Dest, Len, "Harrowen");
         when 4 => Set (Dest, Len, "Veldthain");
         when 5 => Set (Dest, Len, "Nimrel");
         when 6 => Set (Dest, Len, "Cindralor");
         when 7 => Set (Dest, Len, "Lumenfeld");
         when 8 => Set (Dest, Len, "Mariselle");
         when 9 => Set (Dest, Len, "Solenne");
         when 10 => Set (Dest, Len, "Pyrentha");
         when 11 => Set (Dest, Len, "Ashenholt");
         when 12 => Set (Dest, Len, "Calderune");
      end case;
   end District_Of;

end Arena.Names;
