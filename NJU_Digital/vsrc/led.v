module led(
  input clk,
  input rst,
  input [4:0] btn,
  input [9:0] sw,
  output [15:0] ledr,
  output reg [2:0] y
);
  reg [31:0] count;
  reg [10:0] led_flow;

  // output declaration of module encoder83
  
  wire flag;
  
  encoder83 u_encoder83(
    .x    	(sw[7:0]     ),
    .en   	(sw[8]    ),
    .y    	(y     ),
    .flag 	(flag  )
  );
  

  always @(posedge clk) begin
    if (rst) begin led_flow <= 1; count <= 0; end
    else begin
      if (count == 0) led_flow <= {led_flow[0], led_flow[10:1]};
      count <= (count >= 500000 ? 32'b0 : count + 1);
    end
  end

  assign ledr = {led_flow, sw[9], flag, y};

endmodule
