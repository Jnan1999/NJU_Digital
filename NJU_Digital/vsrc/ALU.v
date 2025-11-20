module ALU(sel, A, B, Overflow, Carry, out);
    input [2:0] sel;
    input [3:0] A;
    input [3:0] B;

    output reg Overflow;
    output reg Carry;
    output reg [3:0] out;

    parameter n = 4;

// XOR
    wire [3:0] A_xor_B;
    assign A_xor_B = A ^ B;

// Complement
    wire [n-1:0] A_complement;
    assign A_complement = (A[n-1] == 0?A:{A[n-1], ~A[n-2:0] + 3'b001});
    wire [n-1:0] B_complement;
    assign B_complement = (B[n-1] == 0?B:{B[n-1], ~B[n-2:0] + 3'b001});

// Add and Sub
    wire Cin;
    wire [3:0] t_no_Cin;
    wire [3:0] Result;
    wire [3:0] ResCompl;
    wire OF;
    wire CRY;

    assign Cin = sel[0]; // SUB operation
    assign t_no_Cin = {n{ Cin }}^B_complement;
    assign {CRY,Result} = A_complement + t_no_Cin + {3'b0, Cin};
    assign OF = (A_complement[n-1] == t_no_Cin[n-1]) && (Result [n-1] != A_complement[n-1]);
    assign ResCompl = (Result[n-1] == 0?Result:{Result[n-1], ~Result[n-2:0] + 3'b001});

// Compare
    reg Compare;

    always @(*) begin
        if (A[n-1] ^ B[n-1])
            if (A[n-1] == 1'b0)
                Compare = 1'b0;
            else
                Compare = 1'b1;
        else
            if (A[n-1] && A[n-2:0] > B[n-2:0])
                Compare = 1'b1;
            else if (A[n-1] && A[n-2:0] < B[n-2:0])
                Compare = 1'b0;
            else if (~A[n-1] && A[n-2:0] < B[n-2:0])
                Compare = 1'b1;
            else if (~A[n-1] && A[n-2:0] > B[n-2:0])
                Compare = 1'b0;
            else
                Compare = 1'b0;
    end

// Equal
    wire Equal;
    assign Equal = ~(|A_xor_B);

// MUX
    always @(sel or A or B) begin
        case(sel)
            3'b000:     {Overflow, Carry, out} <= {OF, CRY, ResCompl};         // A+B
            3'b001:     {Overflow, Carry, out} <= {OF, CRY, ResCompl};         // A-B
            3'b010:     {Overflow, Carry, out} <= {2'b0, ~A};             // not A
            3'b011:     {Overflow, Carry, out} <= {2'b0, A & B};          // AND
            3'b100:     {Overflow, Carry, out} <= {2'b0, A | B};          // OR
            3'b101:     {Overflow, Carry, out} <= {2'b0, A_xor_B};        // XOR
            3'b110:     {Overflow, Carry, out} <= {5'b0, Compare};// COMPARE
            3'b111:     {Overflow, Carry, out} <= {5'b0, Equal};  // EQUAL
            default:    {Overflow, Carry, out} <= 6'b00000;      // DEFAULT
        endcase
    end

endmodule