module tb_sync_fifo();
reg clk,rst,wr_en,rd_en;
reg [7:0]data_in;
wire [7:0]data_out;
wire full,empty;
sync_fifo dut(clk,rst,wr_en,rd_en,data_in,data_out,full,empty);
always #5 clk=!clk;

initial begin
clk=1'b0; rst=1'b0;
#6 rst=1'b1;
#5 wr_en=1'b1; data_in=7'b000_1011;
#12 wr_en=1'b1; data_in=7'b111_1011;
#5 data_in = 7'b101_1111;
#5 wr_en=1'b0;
#6 rst=1'b1; rd_en=1'b1;
#50 $finish;
end
endmodule
