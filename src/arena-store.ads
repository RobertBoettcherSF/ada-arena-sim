-- Versioned save buffer. A bad buffer leaves the world unchanged.

package Arena.Store is

   procedure Export (W : World; Buf : out Save_Buffer; Len : out Natural);

   procedure Import
     (W : in out World; Buf : Save_Buffer; Len : Natural; OK : out Boolean);

end Arena.Store;
