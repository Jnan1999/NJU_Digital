module encoder83(x, en, y, flag);
    input [7:0] x;
    input en;
    output reg [2:0] y;
    output flag;
    integer i;
    
    always @(x or en) begin
        if(en) begin
            y = 3'd0;
            for(i = 0; i <= 7; i = i + 1) 
                if(x[i] == 1) 
                    y = i[2:0];
        end
        else 
            y = 3'd0;
    end

    assign flag = (|x) && (en);

endmodule
