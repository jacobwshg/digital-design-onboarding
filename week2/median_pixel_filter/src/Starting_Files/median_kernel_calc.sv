
import pixel_pkg::*;

module median_kernel_calc (
    input  pixel_t [KERNEL_LEN-1:0] [KERNEL_LEN-1:0] kernel_i,
    output pixel_t pixel_o
);

  logic [KERNEL_SIZE-1:0] [PIXEL_W-1:0] kernel_red;
  logic [KERNEL_SIZE-1:0] [PIXEL_W-1:0] kernel_green;
  logic [KERNEL_SIZE-1:0] [PIXEL_W-1:0] kernel_blue;

  pixel_t median_pixel;

  function automatic logic [PIXEL_W-1:0] find_median_channel_packed(
    input logic [KERNEL_SIZE-1:0] [PIXEL_W-1:0] values_i
  );

    return pixel_pkg::find_median_channel(
      values_i[0], values_i[1], values_i[2], values_i[3]
    );

  endfunction: find_median_channel_packed

  generate
    genvar pxid;

    for ( pxid=0; pxid<KERNEL_SIZE; ++pxid )
    begin: genblk_get_kern_px_rgb

      localparam int r = pxid / KERNEL_LEN;
      localparam int c = pxid % KERNEL_LEN;

      assign kernel_red  [pxid] = kernel_i[r][c].red;
      assign kernel_green[pxid] = kernel_i[r][c].green;
      assign kernel_blue [pxid] = kernel_i[r][c].blue;

    end:   genblk_get_kern_px_rgb

  endgenerate

  assign median_pixel.red   = find_median_channel_packed( kernel_red   );
  assign median_pixel.green = find_median_channel_packed( kernel_green );
  assign median_pixel.blue  = find_median_channel_packed( kernel_blue  );

  assign pixel_o = median_pixel;

endmodule

