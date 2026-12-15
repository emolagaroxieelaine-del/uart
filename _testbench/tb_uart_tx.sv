
`timescale 1ns/1ps

module tb_uart_tx;
 localparam int BIT_TIME = 8680; // 1 bit at 115200 baud, in ns

 // signals
 logic clk = 0;
 logic rst_n = 0;
 logic [7:0] tx_data = 8'h00;    // 8-bit parallel input
 logic tx_start = 0;
 logic tx_busy;
 logic tx_line;        // asynchronous serial output

 logic [7:0] rx_byte;   // byte read bac from tx_line

 // 5 bytes to send
 logic [7:0] data_list [5] = '{8'h41, 8'h55, 8'hA5, 8'h00, 8'hFF}; // data_list[0] = 8'h41

 // 50 MHz clock: one cycle = 20ns
 always #10 clk = ~clk;

 // UART transmitter
 uart_tx #(
  .CLK_FREQ(50_000_000),
  .BAUD_RATE(115_200)
 ) dut(
  .clk(clk),
  .rst_n(rst_n),
  .tx_data(tx_data),         // 8-bit parallel input
  .tx_start(tx_start),
  .tx_busy(tx_busy),
  .tx_line(tx_line)          // asynchronous serial output
);

// test sequence
 initial begin
  #50 rst_n = 1;

  // send 1 byte
  for (int i = 0; i < 5; i++) begin
   @(negedge clk);
   tx_data = data_list[i];

   //pulse to start
   tx_start = 1'b1;
   @(negedge clk);
   tx_start = 1'b0;
   @(negedge tx_line); // start bit begins

   // read all the iddle of the bit
   #(BIT_TIME / 2);
   for(int b = 0; b < 8; b++) begin
    #(BIT_TIME);
    rx_byte[b] = tx_line;
   end
   $display("Byte %0d: tx_data = 0x%h", i + 1, data_list[i], rx_byte);
   wait (tx_busy == 0); // ready for the next byte
  end
  #(BIT_TIME);
  $stop;
 end
endmodule