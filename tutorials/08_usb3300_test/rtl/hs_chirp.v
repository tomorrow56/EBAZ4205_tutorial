// Directly attached high-speed device only. All counters use PHY CLKOUT.
// USB 2.0 7.1.7.5. Reset is initiated by the PS after attach debounce.
module hs_chirp(input wire [11:0] gap, input wire clk, reset, start, dir, nxt,
 input wire [1:0] line_state,
 output wire own, output wire [7:0] data, output wire stp,
 output wire normal, ready, failed, output wire [127:0] diag);
localparam WAIT_K=0, END_K=1, CMD=2, SEND=3, STOP=4, SETTLE=5, RUN=6, FAIL=7;
reg [2:0] state;
reg [19:0] elapsed;
reg [11:0] count;
reg j;
// Predict the output for the next edge so that the final mux precedes
// the ULPI IOB registers, including the NoPID command handshake.
// ULPI 1.1, high-speed detection: respond after the qualified peripheral K ends.
// Accept SE0 or J (USB3300 trace 01->10->01), never K or SE1.
// Use the same event for the registered NoPID command and FSM transition.
wire k_ended = (line_state == 2'b00) || (line_state == 2'b01);
reg [11:0] quiet;
always @(posedge clk)
 if(reset || !start || state!=END_K || !k_ended || dir) quiet<=0;
 else if(quiet<gap) quiet<=quiet+1;
wire command = state==END_K && elapsed<420600 && k_ended && !dir && quiet>=gap;
wire hold_cmd = state==CMD && (dir || !nxt) && elapsed<426000;
wire ending = state==SEND && count==2999 && j && elapsed>=660000;
wire next_j = j ^ (count==2999);
assign own = command || state==CMD || state==SEND;
assign data = command || hold_cmd ? 8'h40 :
              (state==SEND && !ending && next_j ? 8'hff : 8'h00);
assign stp = ending;
// USB3300 DS00001783C 6.1.5: after STP wait for the PHY's
// post-chirp LineState update and let the ULPI bus turn around.
reg [5:0] idle_after;
reg saw_rx, completed;
always @(posedge clk) begin
 if(reset || !start || state!=SETTLE) begin
    idle_after<=0; saw_rx<=0; completed<=0;
 end else if(!completed) begin
    if(dir && !nxt) saw_rx<=1;
    if(!saw_rx || line_state!=0 || dir) idle_after<=0;
    else if(idle_after==15) completed<=1;
    else idle_after<=idle_after+1;
 end
end
assign normal = (state==SETTLE && completed) || state==RUN;
assign ready = state==RUN;
assign failed = state==FAIL;
// Observe the negotiation without modifying its handshake. Freeze on RUN/FAIL.
reg [2:0] last_stage;
reg [19:0] cycles, k_run, k_max;
reg [7:0] segments;
reg [31:0] history;
reg [4:0] samples;
reg seen_se0;
assign diag = {history, 12'd0, cycles, 12'd0, k_max,
               8'hd1, segments, samples, seen_se0, nxt, dir,
               line_state, last_stage, state};
always @(posedge clk) begin
 if(reset || !start) begin
  last_stage<=0; cycles<=0; k_run<=0; k_max<=0; segments<=0;
  history<=0; samples<=0; seen_se0<=0;
 end else if(!ready && !failed) begin
  last_stage<=state;
  cycles<=cycles+1;
  if(samples==0 || line_state!=history[1:0]) begin
   history<={history[29:0],line_state};
   if(samples<16) samples<=samples+1;
  end
  if(state==WAIT_K || state==END_K) begin
   if(line_state==0) seen_se0<=1;
   if(line_state==2) begin
    k_run<=k_run+1;
    if(k_run>=k_max) k_max<=k_run+1;
   end else k_run<=0;
  end
  if(state==SEND && !dir && count==2999) segments<=segments+1;
 end
end
always @(posedge clk) begin
 if(reset || !start) begin
  state<=WAIT_K; count<=0; elapsed<=0; j<=0;
 end else begin
  if(!ready && !failed) elapsed<=elapsed+1;
  case(state)
   WAIT_K: begin
    if(elapsed>=420600) state<=FAIL;
    else if(line_state!=2'b10) count<=0;
    else if(count==149) begin state<=END_K; count<=0; end
    else count<=count+1;
   end
   END_K: if(elapsed>=420600) state<=FAIL;
          else if(command) state<=CMD;
   CMD: if(elapsed>=426000) state<=FAIL;
        else if(!dir && nxt) state<=SEND;
   SEND: begin
    if(dir) state<=FAIL;
    else if(count==2999) begin
     count<=0; j<=!j;
     if(j && elapsed>=660000) state<=STOP;
    end else count<=count+1;
   end
   STOP: begin state<=SETTLE; elapsed<=0; end
   SETTLE: if(elapsed==14999) state<=completed ? RUN : FAIL;
   default: state<=state;
  endcase
 end
end
endmodule
