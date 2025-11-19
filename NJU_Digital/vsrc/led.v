module led(
  input clk,
  input rst,
  input [4:0] btn,
  input [10:0] sw,

  output [15:0] ledr
);

  reg [31:0] count;
  reg [9:0] led_flow;

  // output declaration of module encoder83
  
  // wire flag;
  
  wire Overflow;
  wire Carry;
  wire [3:0] out;

  ALU u_ALU(
    .sel    	(sw[10:8]),
    .A   	    (sw[7:4] ),
    .B    	  (sw[3:0] ),
    .Overflow (Overflow),
    .Carry    (Carry),
    .out   	  (out)
  );
  

  always @(posedge clk) begin
    if (rst) begin led_flow <= 1; count <= 0; end
    else begin
      if (count == 0) led_flow <= {led_flow[0], led_flow[9:1]};
      count <= (count >= 500000 ? 32'b0 : count + 1);
    end
  end

  assign ledr = {led_flow, Overflow, Carry ,out};

endmodule
