module sync_fifo(clk,rst,wr_en,rd_en,data_in,data_out,full,empty);
input clk,rst,wr_en,rd_en;
input [7:0]data_in;
output reg  [7:0]data_out;
output full,empty;

reg [3:0]wrt_ptr,rd_ptr;
reg [7:0]mem[0:7];
 // WRITE LOGIC
always@(posedge clk or negedge rst) begin
if(!rst) 
wrt_ptr<=0;
else if(wr_en && !full) begin
mem[wrt_ptr[2:0]]<=data_in;
wrt_ptr<=wrt_ptr+1'b1;
end
end
//READ LOGIC
always@(posedge clk or negedge rst) begin
if(!rst)
rd_ptr<=0;
else if(rd_en && !empty) begin
data_out<=mem[rd_ptr[2:0]];
rd_ptr<=rd_ptr+1'b1; end
end

// Logic for full and empty : To distinguish for both logic we added extra bit for the pointing address 
assign empty= (rd_ptr == wrt_ptr)?1'b1:1'b0;
assign full= (rd_ptr == {!wrt_ptr[3],wrt_ptr[2:0]})?1'b1:1'b0;

endmodule
