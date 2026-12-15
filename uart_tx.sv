/* =======================================================
                     UART TRANSMITTER
==========================================================
Description:
 This UART transmitter supports a communication format of 
 8 bits, 1 start bit, and 1 stop bit, with no parity.

Design Engineer:
 Emolaga, Roxie Elaine V.

Date:
 15 Dec 2026
--------------------------------------------------------- */
module uart_tx #(
 parameter int CLK_FREQ = 50_000_000,
 parameter int BAUD_RATE = 115_200
) (
 input logic clk,
 input logic rst_n,
 input logic [7:0] tx_data,    // 8-bit parallel input
 input logic tx_start,
 output logic tx_busy,
 output logic tx_line          // asynchronous serial output
);
logic tick;

// baud rate generator
baud_gen #(
 .CLK_FREQ(CLK_FREQ),
 .BAUD_RATE(BAUD_RATE),
 .OVERSAMPLE(1)
) u_baud (
 .clk(clk),
 .rst_n(rst_n),
 .tick(tick)
);

// state machine
typedef enum logic {
    IDLE,                     // line HIGH, wait for tx_start
    SEND                      // send 10 bis (start, 8 data, stop), one bit per 
} state_t ;
state_t state;
logic [9:0] shift_reg;
logic [3:0] bit_idx;

always_ff @(posedge clk, negedge rst_n) begin
 if (!rst_n) begin
  state <= IDLE;
  tx_busy <= 1'b0;
  tx_line <= 1'b1;
  shift_reg <= '1;
  bit_idx <= '0;
 end
 else begin
  case(state)
  IDLE: begin
   tx_line <= 1'b1;
   if (tx_start) begin
    shift_reg <= {1'b1, tx_data, 1'b0}; // load frame: stop (1), data, start (0)
    bit_idx <= 0;
    tx_busy <= 1'b1;
    state <= SEND;
   end
  end
  SEND: begin
   if (tick) begin
    tx_line <= shift_reg[0];
    shift_reg <= {1'b1, shift_reg[9:1]};
    if (bit_idx == 4'd9) begin
     tx_busy <= 1'b0;
     state <= IDLE;
   end
   else bit_idx <= bit_idx + 1'b1;
  end
  end
  default: state <= IDLE;
  endcase
 end
end

endmodule