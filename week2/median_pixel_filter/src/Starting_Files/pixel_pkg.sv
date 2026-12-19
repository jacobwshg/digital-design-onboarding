
package pixel_pkg;

  localparam int PIXEL_W     = 8;  // Every color channel is 8 bits wide
  localparam int KERNEL_LEN  = 2;  // We are using a 2x2 kernel
  localparam int KERNEL_SIZE = KERNEL_LEN ** 2;  
 
  /* 
    Packed struct acts like a bundle of bits (Usually what you want for RTL/Synthesis)
    For inputs / outputs
  */
  typedef struct packed {
    logic [PIXEL_W-1:0] red;
    logic [PIXEL_W-1:0] green;
    logic [PIXEL_W-1:0] blue;
  } pixel_t;

  /* 
    Take 4 pixel colors and return a value representing the adverage of the two median values
  */
  function automatic logic [PIXEL_W-1:0] find_median_channel(
    input logic [PIXEL_W-1:0] value_0_i,
    input logic [PIXEL_W-1:0] value_1_i,
    input logic [PIXEL_W-1:0] value_2_i,
    input logic [PIXEL_W-1:0] value_3_i
  );

    // Stage 1: sort v0, v1 w.r.t each other 
    // and sort v2, v3 w.r.t each other
    logic s1_gt_01;
    logic s1_gt_23;
    logic [PIXEL_W-1:0] s1_v0;
    logic [PIXEL_W-1:0] s1_v1;
    logic [PIXEL_W-1:0] s1_v2;
    logic [PIXEL_W-1:0] s1_v3;

    // Stage 2: find the median pair from the two sorted pairs
    logic s2_lt_02;
    logic s2_lt_13;
    logic [PIXEL_W-1:0] s2_v1;
    logic [PIXEL_W-1:0] s2_v2;

    logic [PIXEL_W:0]   median_sum;

    begin
      s1_v0 = value_0_i;
      s1_v1 = value_1_i;
      s1_v2 = value_2_i;
      s1_v3 = value_3_i;

      s1_gt_01 = ( value_0_i > value_1_i );
      s1_gt_23 = ( value_2_i > value_3_i );
      if ( s1_gt_01 )
      begin
        { s1_v0, s1_v1 } = { value_1_i, value_0_i };
      end
      if ( s1_gt_23 )
      begin
        { s1_v2, s1_v3 } = { value_3_i, value_2_i };
      end

      s2_v1 = s1_v1;
      s2_v2 = s1_v2;
      s2_lt_02 = ( s1_v0 <= s1_v2 );
      s2_lt_13 = ( s1_v1 <= s1_v3 );

      // Sort the color values using the swap method 
      // value_1 and value_2 will end up being the median values
      /*
       * After stage 1, v0 <= v1, v2 <= v3
       * Stage 2 cases:
       *   v2 <= v3 <= v0             <= v1
       *         v2 <= v0 <= v3       <= v1
       *         v2 <= v0             <= v1 <= v3
       *               v0 <= v2 <= v3 <= v1
       *               v0       <= v2 <= v1 <= v3
       *               v0             <= v1 <= v2 <= v3
       *
       */
      case ( { s2_lt_02, s2_lt_13 } )
        2'b00:
        begin
          // v2, v3, v0, v1
          // v2, v0, v3, v1
          s2_v1 = s1_v0;
          s2_v2 = s1_v3;
        end

        2'b01:
        begin
          // v2, v0, v1, v3
          s2_v1 = s1_v0;
          s2_v2 = s1_v1;
        end

        2'b10:
        begin
          // v0, v2, v3, v1
          s2_v1 = s1_v2;
          s2_v2 = s1_v3;
        end

        2'b11:
        begin
          // v0, v2, v1, v3
          // v0, v1, v2, v3
          s2_v1 = s1_v1;
          s2_v2 = s1_v2;
        end

        default:
        begin
        end
      endcase

      // TODO: Find and return the adverage of value_1 + value_2 
      // Return this value in the variable 'find_median_channel'
      median_sum = 'd1;
      median_sum += s2_v1;
      median_sum += s2_v2;
      median_sum >>= 1;
    end

    return median_sum[PIXEL_W-1:0];

  endfunction: find_median_channel

endpackage

