
import pixel_pkg::*;

module median_filter #(
  parameter int IMAGE_LEN    = 1080,
  parameter int IMAGE_HEIGHT = 720
) (
  input  logic clk,
  input  logic rst,           // synchronous reset high
  input  logic start_i,       // starting a new frame
  input  logic pixel_valid_i, // current input pixel is valid
  input  pixel_t pixel_i,     // input pixel data

  output logic done_o,        // the whole image is filtered
  output logic pixel_valid_o, // current output pixel is valid
  output pixel_t pixel_o      // output pixel data
);

  //NOTE: Remember, _q means the signal is clocked, _d means the signal is combinational

  // Local parameters
  localparam int X_COUNTER_W = $clog2(IMAGE_LEN   ) + 1;
  localparam int Y_COUNTER_W = $clog2(IMAGE_HEIGHT) + 1;

  // FSM States
  // One should represent the current state, then next represents the next state
  typedef enum logic [2:0]
  {
    S_IDLE, S_CALCULATE, S_DONE
  } fsm_state_t;

  fsm_state_t fsm_state_d, fsm_state_q;

  // Row/Col Counters
  // Each counter needs an _q signal to store the counter value, and an _d signal to update that value
  logic [X_COUNTER_W-1:0] x_d, x_q;
  logic [Y_COUNTER_W-1:0] y_d, y_q;

  // Control Signals
  logic x_inbounds;
  logic y_inbounds;
  // x_q, y_q tracks position of the pixel that gets registered at the next 
  // edge, so the matching kernel-valid should become available also at the 
  // next edge
  logic kernel_valid_d, kernel_valid_q;

  // Storage Buffer to hold pixels
  pixel_t [IMAGE_LEN-3 :0]                  pixel_shift_reg_q;
  pixel_t [KERNEL_LEN-1:0] [KERNEL_LEN-1:0] kernel_q;
  pixel_t [KERNEL_LEN-1:0] [KERNEL_LEN-1:0] kernel;
  pixel_t pixel;

  assign kernel = kernel_q;

  assign done = (fsm_state_d === S_DONE) && (fsm_state_q !== S_DONE);

  assign done_o        = done;
  assign pixel_valid_o = kernel_valid_q;
  assign pixel_o       = pixel;

  always_ff @ (posedge clk)
  begin: proc_fsm_state_reg
    if (rst)
    begin
      fsm_state_q <= S_IDLE;
    end
    else
    begin
      fsm_state_q <= fsm_state_d;
    end
  end  : proc_fsm_state_reg

  // Compute next State
  always_comb
  begin: proc_fsm_nextstate
    // TODO: Place your default values to avoid latches
    fsm_state_d = fsm_state_q;

    // TODO Write a case statement to decode the next state logic
    // This is the 1st process in your two process FSM
    case (fsm_state_q)
      S_IDLE:
      begin
        if (start_i)
        begin
          fsm_state_d = S_CALCULATE;
        end
      end

      S_CALCULATE:
      begin
        if (y_q > IMAGE_HEIGHT-1)
        begin
          fsm_state_d = S_DONE;
        end
      end

      S_DONE:
      begin
      end

      default:
      begin
        fsm_state_d = S_IDLE;
      end
    endcase
  end: proc_fsm_nextstate

  always_ff @ (posedge clk)
  begin: proc_counter_reg
    if (rst)
    begin
      x_q <= 'h0;
      y_q <= 'h0;
      kernel_valid_q <= 1'b0;
    end
    else
    begin
      if (fsm_state_q === S_CALCULATE)
      begin
        x_q <= x_d;
        y_q <= y_d;
      end
      kernel_valid_q <= (fsm_state_q === S_CALCULATE) && kernel_valid_d;
    end
  end  : proc_counter_reg

  always_comb
  begin: proc_counter_comb
    x_d = x_q;
    y_d = y_q;

    if ( (fsm_state_q === S_CALCULATE) && pixel_valid_i )
    begin
      if (x_q === IMAGE_LEN-1)
      begin
        x_d = 'h0;
        y_d = y_q + 1'h1;
      end
      else
      begin
        x_d = x_q + 1'h1;
      end
    end
  end  : proc_counter_comb

  // If the x counter is inbounds, set x_inbounds = 1, if y counter is inbounds, set y_inbounds = 1, else 0
  always_comb
  begin: proc_check_bounds

   x_inbounds   = (x_q > 0) && (x_q < IMAGE_LEN   );
   y_inbounds   = (y_q > 0) && (y_q < IMAGE_HEIGHT);
   kernel_valid_d = (fsm_state_q === S_CALCULATE) && (x_inbounds && y_inbounds);

  end  : proc_check_bounds

  always_ff @ (posedge clk)
  begin: proc_px_buf_reg
    if (pixel_valid_i)
    begin
      kernel_q[0][0] <= pixel_i;
      kernel_q[0][1] <= kernel_q[0][0];

      pixel_shift_reg_q[0]             <= kernel_q[0][1];
      pixel_shift_reg_q[IMAGE_LEN-3:1] <= pixel_shift_reg_q[IMAGE_LEN-4:0];

      kernel_q[1][0] <= pixel_shift_reg_q[IMAGE_LEN-3];
      kernel_q[1][1] <= kernel_q[1][0];
    end
  end  : proc_px_buf_reg

  // Instantiate an instance of the 'median_kernel_calc' module
  median_kernel_calc u_kern_calc(
    .kernel_i(kernel),
    .pixel_o (pixel)
  );

  /*
  always_ff @ (negedge clk)
  begin: proc_disp_kern
    if ( kernel_valid )
    begin
      $display( "@%0t [ median_filter ] KERNEL:", $time );
      $write  ( "\t\t( %0d, %0d, %0d )", kernel[1][1].red, kernel[1][1].green, kernel[1][1].blue );
      $display( "\t\t( %0d, %0d, %0d )", kernel[1][0].red, kernel[1][0].green, kernel[1][0].blue );
      $write  ( "\t\t( %0d, %0d, %0d )", kernel[0][1].red, kernel[0][1].green, kernel[0][1].blue );
      $display( "\t\t( %0d, %0d, %0d )", kernel[0][0].red, kernel[0][0].green, kernel[0][0].blue );
    end
  end  : proc_disp_kern
  */

endmodule: median_filter

