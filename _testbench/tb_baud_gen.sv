// testbench for baud rate generator
`timescale 1ns/1ps

module tb_baud_gen;
    logic clk = 0;
    logic rst_n = 0;
    logic tick;

    always #10 clk = ~clk;

    baud_gen #(
        .CLK_FREQ(50_000_000),
        .BAUD_RATE(115_200),    // Desired baud rate in bits
        .OVERSAMPLE(16)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .tick(tick)
    );

    
// Count clock cycles between ticks
	int clk_count = 0;

	always @(posedge clk) begin
		 if (!rst_n)
			  clk_count <= 0;
		 else if (tick) begin
			  $display("Tick at %0t ns, %0d clock cycles",
						  $time, clk_count);
			  clk_count <= 0;
		 end
		 else
			  clk_count <= clk_count + 1;
	end


    // test sequence
    initial begin
        #50 rst_n = 1;
        #50000;
        $stop;

    end
endmodule