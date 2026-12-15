module ai_acc(clk, rst, start, done, result, x1, x2, x3, x4, w1, w2, w3, w4);
  input clk, rst, start;
  input [7:0] x1, x2, x3, x4;
  input [7:0] w1, w2, w3, w4;
  output reg done;
  output reg [17:0] result;
  
  reg [7:0] x1reg, x2reg, x3reg, x4reg;
  reg [7:0] w1reg, w2reg, w3reg, w4reg;
  reg [1:0] state;
  
  localparam IDLEs = 2'b00;
  localparam MULTIPLYs = 2'b01;
  localparam ADDs = 2'b10;
  localparam DONEs = 2'b11;
   
  reg [15:0] p1, p2, p3, p4;
  reg [16:0] s1, s2;
  
  always @ (posedge clk) 
  begin
    if (rst)
      begin
        state <= IDLEs;
        done <= 1'b0;
        result <= 18'd0;
        x1reg <= 8'd0; x2reg <= 8'd0; x3reg <= 8'd0; x4reg <= 8'd0;
        w1reg <= 8'd0; w2reg <= 8'd0; w3reg <= 8'd0; w4reg <= 8'd0;
        p1 <= 16'd0; p2 <= 16'd0; p3 <= 16'd0; p4 <= 16'd0;
        s1 <= 17'd0; s2 <= 17'd0;
      end
    else 
      begin
        case(state)
          IDLEs:
           begin
            done <= 1'b0;
            if (start)
              begin
                x1reg <= x1; x2reg <= x2; x3reg <= x3; x4reg <= x4; w1reg <= w1; w2reg <= w2; w3reg <= w3; w4reg <= w4;
                state <= MULTIPLYs;
              end
            else 
              begin
                state <= IDLEs;
              end
           end
           
          MULTIPLYs:
           begin
             p1 <= x1reg * w1reg;
             p2 <= x2reg * w2reg;
             p3 <= x3reg * w3reg;
             p4 <= x4reg * w4reg;
             state <= ADDs;
           end
           
          ADDs:
           begin
             s1 <= p1 + p2;
             s2 <= p3 + p4;
             state <= DONEs;
           end
  
          DONEs:
           begin
             result <= s1 + s2;
             done <= 1'b1;
             state <= IDLEs;
           end
          
          default:
           begin
               state <= IDLEs;
           end 
    
        endcase
      end    
  end
endmodule
