module rc4(input clk,
           input nrst,
           input start,
           input enc,
           output eoc,
           input[63:0] plaintext, /* 0123456789abcdef */
           input[127:0] key, /* 0123456789abcdef0123456789abcdef */
           output[63:0] ciphertext); /* 75b7878099e0c596 */

reg[8:0] i = 0;
reg[9:0] w = 0;   
reg[8:0] j = 0, l = 0;
reg[3:0] k = 0;
reg[8:0] S[255:0];

reg[127:0] KP;
reg[7:0] T;

reg[8:0] cb;
reg[8:0] swap, tmp;
reg[63:0] cout, msg;

// FSM current and new states.
reg[2:0] STATE_Current, STATE_New;

// FSM states.
localparam STATE_0_Init = 3'd0,
           STATE_1_S_Init = 3'd1, // Initialize S array.
           STATE_2_S_Shuffle = 3'd2, // Shuffle S array.
           STATE_3_Stream_Out = 3'd3,
           STATE_4_Final = 3'd4,
           STATE_5_PlaceHolder = 3'd5,
	   STATE_6_PlaceHolder = 3'd6,
	   STATE_7_PlaceHolder = 3'd7;

// FSM transition.
always @(posedge clk or negedge nrst) begin
  if (!nrst) begin
    STATE_Current <= STATE_0_Init;
  end
  else begin 
    STATE_Current <= STATE_New;
  end
end

// Sequential logic.
always @(posedge clk) begin
  if (!nrst) begin
    i <= 0; k <= 0;
    l = 0; j = 0;
    msg = plaintext;
  end
  else begin
    unique case (STATE_Current)
      STATE_1_S_Init: begin	 
	S[i[7:0]] <= i;
	 
	if (i < 9'h0FF) begin
          i <= i + 1'b1;
	end	 
	else begin
	  i <= 0;
	  j = 0;
	   
	  /* for (w = 0; w < 256; w ++) begin
	    $display("S[%0h] values: %0h", w, S[w[7:0]]);
	  end */
        end
     end

     STATE_2_S_Shuffle: begin
       // KSA.
       KP = key << (i[3:0] * 8); 
       T = KP[127:120]; 
       j = (j + S[i[7:0]] + 9'(T)) % 9'd256;

       /* $write("KP = %0h ", KP); $write("T = %0d ", T);
       $write("i, j = %0d", i); $write(", %0d", j); $display(""); */

       // Swap.
       swap = S[i[7:0]];
       S[i[7:0]] = S[j[7:0]]; 
       S[j[7:0]] = swap;

       if (i < 9'h0FF) begin
	 i <= i + 1'b1;
       end
       else begin
	 /* for (w = 0; w < 256; w ++) begin
	    $display("S[%0h] values: %0h", w, S[w[7:0]]);
	 end

	 for (w = 0; w < 256; w ++) begin
	    $write("%0h", S[w[7:0]]);
	 end

	 $display(""); */
	  
	 i <= 0;
	 j = 0;
       end
     end // case: STATE_2_S_Shuffle

      STATE_3_Stream_Out: begin
        l = (l + 1) % 9'd256;
	j = (j + S[l[7:0]]) % 9'd256;

	// Swap.
	swap = S[l[7:0]];
	S[l[7:0]] = S[j[7:0]]; 
	S[j[7:0]] = swap;

	tmp = S[l[7:0]] + S[j[7:0]];
	cb = S[tmp[7:0]];

	if (k > 0) begin
	  cout = cout << 8; msg = msg << 8;
	end

	cout[7:0] = cb[7:0] ^ msg[63:56];

	/* $display("cout[63:56]: %0h || msg[63:56]: %0h", cout[63:56], msg[63:56]);
        $display("cb: %0h || cout: %0h || msg: %0h", cb[7:0], cout, msg); */

        k <= k + 1; 
      end // case: STATE_3_Stream_Out

      default: begin
      end
      
    endcase // unique case (STATE_Current)
  end // else: !if(!nrst)
end // always @ (posedge clk)
   
// FSM transition (next).
always @(STATE_Current) begin
   STATE_New = STATE_Current;

   unique case (STATE_Current)
     STATE_0_Init: begin
       STATE_New = STATE_1_S_Init;
     end
     
     STATE_1_S_Init: begin
       if (i == 9'h0FF) begin
           STATE_New = STATE_2_S_Shuffle;
       end
       else begin
       end
     end
     
     STATE_2_S_Shuffle: begin
       if (i == 9'h0FF) begin
	   STATE_New = STATE_3_Stream_Out;
       end
       else begin
       end	
     end // case: STATE_2_S_Shuffle
     
     STATE_3_Stream_Out: begin
       if (k == 4'b0111) begin
	   STATE_New = STATE_4_Final;
       end
       else begin
       end
     end
     
     STATE_4_Final: begin	
     end
     
     // Place-holder transitions.
     STATE_5_PlaceHolder: begin
       STATE_New = STATE_0_Init;
     end
     
     STATE_6_PlaceHolder: begin
       STATE_New = STATE_0_Init;
     end
     
     STATE_7_PlaceHolder: begin
       STATE_New = STATE_0_Init;
     end
   endcase // unique case (STATE_Current)
end // always @ (STATE_Current)

assign ciphertext = cout; /* 75b7878099e0c596 */
assign eoc = (STATE_Current == STATE_4_Final) ? 1'b1 : 1'b0;
 
endmodule // rc4
