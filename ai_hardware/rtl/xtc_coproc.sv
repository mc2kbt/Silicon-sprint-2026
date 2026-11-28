// Xtc coprocessor: area/timing optimised implementation.
// Simple instructions answer in one cycle; XLD/XST use the 1-cycle-latency DTCM
// port; the expensive instructions (XMAC4, XRQ, XEXP, XRCP, XISQRT) are split
// over several PCPI cycles with pcpi_wait, so the synthesised clock is short.
module xtc_coproc (
  input  logic         clk,
  input  logic         rst_n,
  input  logic         pcpi_valid,
  input  logic [31:0]  pcpi_insn,
  input  logic [31:0]  pcpi_rs1,
  input  logic [31:0]  pcpi_rs2,
  output logic         pcpi_wr,
  output logic [31:0]  pcpi_rd,
  output logic         pcpi_wait,
  output logic         pcpi_ready,
  output logic         dtcm_b_req,
  output logic         dtcm_b_we,
  output logic [31:0]  dtcm_b_addr,
  output logic [127:0] dtcm_b_wdata,
  output logic [15:0]  dtcm_b_wmask,
  input  logic [127:0] dtcm_b_rdata,
  output logic         trace_vd_valid,
  output logic [3:0]   trace_vd_idx,
  output logic [127:0] trace_vd_data
);
function [7:0] exp_lut;
  input [7:0] d;
  case (d)
    8'd0: exp_lut = 8'd255;
    8'd1: exp_lut = 8'd240;
    8'd2: exp_lut = 8'd225;
    8'd3: exp_lut = 8'd211;
    8'd4: exp_lut = 8'd199;
    8'd5: exp_lut = 8'd187;
    8'd6: exp_lut = 8'd175;
    8'd7: exp_lut = 8'd165;
    8'd8: exp_lut = 8'd155;
    8'd9: exp_lut = 8'd145;
    8'd10: exp_lut = 8'd136;
    8'd11: exp_lut = 8'd128;
    8'd12: exp_lut = 8'd120;
    8'd13: exp_lut = 8'd113;
    8'd14: exp_lut = 8'd106;
    8'd15: exp_lut = 8'd100;
    8'd16: exp_lut = 8'd94;
    8'd17: exp_lut = 8'd88;
    8'd18: exp_lut = 8'd83;
    8'd19: exp_lut = 8'd78;
    8'd20: exp_lut = 8'd73;
    8'd21: exp_lut = 8'd69;
    8'd22: exp_lut = 8'd64;
    8'd23: exp_lut = 8'd61;
    8'd24: exp_lut = 8'd57;
    8'd25: exp_lut = 8'd53;
    8'd26: exp_lut = 8'd50;
    8'd27: exp_lut = 8'd47;
    8'd28: exp_lut = 8'd44;
    8'd29: exp_lut = 8'd42;
    8'd30: exp_lut = 8'd39;
    8'd31: exp_lut = 8'd37;
    8'd32: exp_lut = 8'd35;
    8'd33: exp_lut = 8'd32;
    8'd34: exp_lut = 8'd30;
    8'd35: exp_lut = 8'd29;
    8'd36: exp_lut = 8'd27;
    8'd37: exp_lut = 8'd25;
    8'd38: exp_lut = 8'd24;
    8'd39: exp_lut = 8'd22;
    8'd40: exp_lut = 8'd21;
    8'd41: exp_lut = 8'd20;
    8'd42: exp_lut = 8'd18;
    8'd43: exp_lut = 8'd17;
    8'd44: exp_lut = 8'd16;
    8'd45: exp_lut = 8'd15;
    8'd46: exp_lut = 8'd14;
    8'd47: exp_lut = 8'd14;
    8'd48: exp_lut = 8'd13;
    8'd49: exp_lut = 8'd12;
    8'd50: exp_lut = 8'd11;
    8'd51: exp_lut = 8'd11;
    8'd52: exp_lut = 8'd10;
    8'd53: exp_lut = 8'd9;
    8'd54: exp_lut = 8'd9;
    8'd55: exp_lut = 8'd8;
    8'd56: exp_lut = 8'd8;
    8'd57: exp_lut = 8'd7;
    8'd58: exp_lut = 8'd7;
    8'd59: exp_lut = 8'd6;
    8'd60: exp_lut = 8'd6;
    8'd61: exp_lut = 8'd6;
    8'd62: exp_lut = 8'd5;
    8'd63: exp_lut = 8'd5;
    8'd64: exp_lut = 8'd5;
    8'd65: exp_lut = 8'd4;
    8'd66: exp_lut = 8'd4;
    8'd67: exp_lut = 8'd4;
    8'd68: exp_lut = 8'd4;
    8'd69: exp_lut = 8'd3;
    8'd70: exp_lut = 8'd3;
    8'd71: exp_lut = 8'd3;
    8'd72: exp_lut = 8'd3;
    8'd73: exp_lut = 8'd3;
    8'd74: exp_lut = 8'd2;
    8'd75: exp_lut = 8'd2;
    8'd76: exp_lut = 8'd2;
    8'd77: exp_lut = 8'd2;
    8'd78: exp_lut = 8'd2;
    8'd79: exp_lut = 8'd2;
    8'd80: exp_lut = 8'd2;
    8'd81: exp_lut = 8'd2;
    8'd82: exp_lut = 8'd2;
    8'd83: exp_lut = 8'd1;
    8'd84: exp_lut = 8'd1;
    8'd85: exp_lut = 8'd1;
    8'd86: exp_lut = 8'd1;
    8'd87: exp_lut = 8'd1;
    8'd88: exp_lut = 8'd1;
    8'd89: exp_lut = 8'd1;
    8'd90: exp_lut = 8'd1;
    8'd91: exp_lut = 8'd1;
    8'd92: exp_lut = 8'd1;
    8'd93: exp_lut = 8'd1;
    8'd94: exp_lut = 8'd1;
    8'd95: exp_lut = 8'd1;
    8'd96: exp_lut = 8'd1;
    8'd97: exp_lut = 8'd1;
    8'd98: exp_lut = 8'd1;
    8'd99: exp_lut = 8'd1;
    default: exp_lut = 8'd0;
  endcase
endfunction


  function [7:0] sat8_x;
    input signed [127:0] x;
    begin
      if (x > 127) sat8_x = 8'd127;
      else if (x < -128) sat8_x = 8'h80;
      else sat8_x = x[7:0];
    end
  endfunction

  logic [127:0] vreg [0:15];

  wire [6:0]  opcode = pcpi_insn[6:0];
  wire [2:0]  f3     = pcpi_insn[14:12];
  wire [6:0]  f7     = pcpi_insn[31:25];
  wire [4:0]  rr1    = pcpi_insn[19:15];
  wire [4:0]  rr2    = pcpi_insn[24:20];
  wire [4:0]  rd_f   = pcpi_insn[11:7];
  wire is_c0 = (opcode == 7'h0b);
  wire is_c1 = (opcode == 7'h2b);
  wire ours  = is_c0 || is_c1;
  wire [3:0] vd  = rd_f[3:0];
  wire [3:0] vs  = f7[3:0];
  wire [3:0] vs1 = rr1[3:0];
  wire [3:0] vs2 = rr2[3:0];
  wire [1:0] k   = f7[5:4];
  wire       rq_r= f7[6];
  wire [31:0] mem_addr = (pcpi_rs1 + pcpi_rs2) & 32'hffff_fff0;

  // multi: 0 none, 1 XMAC4, 2 XRQ, 3 XEXP, 4 XRCP, 5 XISQRT
  logic [2:0]  multi;
  logic        valid, is_mem, is_store, vd_wr, rs_wr;
  logic [31:0] rs_data;
  logic [127:0] vd_data;

  always_comb begin
    valid=1'b0; is_mem=1'b0; is_store=1'b0; vd_wr=1'b0; rs_wr=1'b0;
    rs_data=32'h0; vd_data=128'h0; multi=3'd0;

    if (is_c0) begin
      case (f3)
        3'd0: if (f7==7'h00 && !rd_f[4]) begin
                 valid=1'b1; is_mem=1'b1; vd_wr=1'b1; vd_data=dtcm_b_rdata; end
        3'd1: if (f7==7'h00 && rr2==5'd0 && !rd_f[4]) begin
                 valid=1'b1; vd_wr=1'b1; vd_data={4{pcpi_rs1}}; end
        3'd2: if (f7==7'h00 && !rr1[4] && !rr2[4] && rr2[1:0]==2'b00 && !rd_f[4]) begin
                 valid=1'b1; multi=3'd1; end
        3'd3: if (f7==7'h00 && !rr1[4] && !rr2[4] && !rd_f[4]) begin
                 integer s;
                 valid=1'b1; vd_wr=1'b1; vd_data=vreg[vd];
                 for (integer i=0; i<16; i=i+1) begin
                   s = $signed(vreg[vs1][8*i +: 8]) + $signed(vreg[vs2][8*i +: 8]);
                   vd_data[8*i +: 8] = sat8_x(s);
                 end
              end
        3'd4: if (!rd_f[4]) begin valid=1'b1; multi=3'd2; end
        3'd5: if (f7[6:4]==3'b000 && rr2==5'd0 && !rd_f[4]) begin valid=1'b1; multi=3'd3; end
        default: ;
      endcase
    end else if (is_c1) begin
      case (f3)
        3'd0: if (f7[6:4]==3'b000 && rd_f==5'd0) begin
                 valid=1'b1; is_mem=1'b1; is_store=1'b1; end
        3'd1: if (f7[6]==1'b0 && rr1==5'd0 && rr2==5'd0) begin
                 valid=1'b1; rs_wr=1'b1; rs_data=vreg[vs][32*k +: 32]; end
        3'd2: if (f7[6:4]==3'b000 && rr2==5'd0) begin
                 integer b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12, b13, b14, b15;
                 integer m0, m1, m2, m3, m4, m5, m6, m7;
                 integer n0, n1, n2, n3;
                 integer q0, q1, best;
                 valid=1'b1; rs_wr=1'b1;
                 b0 = $signed(vreg[vs][8*0 +: 8]);
                 b1 = $signed(vreg[vs][8*1 +: 8]);
                 b2 = $signed(vreg[vs][8*2 +: 8]);
                 b3 = $signed(vreg[vs][8*3 +: 8]);
                 b4 = $signed(vreg[vs][8*4 +: 8]);
                 b5 = $signed(vreg[vs][8*5 +: 8]);
                 b6 = $signed(vreg[vs][8*6 +: 8]);
                 b7 = $signed(vreg[vs][8*7 +: 8]);
                 b8 = $signed(vreg[vs][8*8 +: 8]);
                 b9 = $signed(vreg[vs][8*9 +: 8]);
                 b10 = $signed(vreg[vs][8*10 +: 8]);
                 b11 = $signed(vreg[vs][8*11 +: 8]);
                 b12 = $signed(vreg[vs][8*12 +: 8]);
                 b13 = $signed(vreg[vs][8*13 +: 8]);
                 b14 = $signed(vreg[vs][8*14 +: 8]);
                 b15 = $signed(vreg[vs][8*15 +: 8]);
                 m0 = (b0 > b1) ? b0 : b1;
                 m1 = (b2 > b3) ? b2 : b3;
                 m2 = (b4 > b5) ? b4 : b5;
                 m3 = (b6 > b7) ? b6 : b7;
                 m4 = (b8 > b9) ? b8 : b9;
                 m5 = (b10 > b11) ? b10 : b11;
                 m6 = (b12 > b13) ? b12 : b13;
                 m7 = (b14 > b15) ? b14 : b15;
                 n0 = (m0 > m1) ? m0 : m1;
                 n1 = (m2 > m3) ? m2 : m3;
                 n2 = (m4 > m5) ? m4 : m5;
                 n3 = (m6 > m7) ? m6 : m7;
                 q0 = (n0 > n1) ? n0 : n1;
                 q1 = (n2 > n3) ? n2 : n3;
                 best = (q0 > q1) ? q0 : q1;
                 rs_data = (best > $signed(pcpi_rs1)) ? best[31:0] : pcpi_rs1;
              end
        3'd3: if (f7[6:4]==3'b000 && rr2==5'd0) begin
                 logic [31:0] s0, s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11, s12, s13, s14, s15;
                 logic [31:0] t0, t1, t2, t3, t4, t5, t6, t7;
                 logic [31:0] u0, u1, u2, u3;
                 logic [31:0] q0, q1;
                 valid=1'b1; rs_wr=1'b1;
                 s0 = {24'h0, vreg[vs][8*0 +: 8]};
                 s1 = {24'h0, vreg[vs][8*1 +: 8]};
                 s2 = {24'h0, vreg[vs][8*2 +: 8]};
                 s3 = {24'h0, vreg[vs][8*3 +: 8]};
                 s4 = {24'h0, vreg[vs][8*4 +: 8]};
                 s5 = {24'h0, vreg[vs][8*5 +: 8]};
                 s6 = {24'h0, vreg[vs][8*6 +: 8]};
                 s7 = {24'h0, vreg[vs][8*7 +: 8]};
                 s8 = {24'h0, vreg[vs][8*8 +: 8]};
                 s9 = {24'h0, vreg[vs][8*9 +: 8]};
                 s10 = {24'h0, vreg[vs][8*10 +: 8]};
                 s11 = {24'h0, vreg[vs][8*11 +: 8]};
                 s12 = {24'h0, vreg[vs][8*12 +: 8]};
                 s13 = {24'h0, vreg[vs][8*13 +: 8]};
                 s14 = {24'h0, vreg[vs][8*14 +: 8]};
                 s15 = {24'h0, vreg[vs][8*15 +: 8]};
                 t0 = s0 + s1;
                 t1 = s2 + s3;
                 t2 = s4 + s5;
                 t3 = s6 + s7;
                 t4 = s8 + s9;
                 t5 = s10 + s11;
                 t6 = s12 + s13;
                 t7 = s14 + s15;
                 u0 = t0 + t1;
                 u1 = t2 + t3;
                 u2 = t4 + t5;
                 u3 = t6 + t7;
                 q0 = u0 + u1;
                 q1 = u2 + u3;
                 rs_data = pcpi_rs1 + q0 + q1;
              end
        3'd4: if (f7==7'h00 && rr2==5'd0) begin valid=1'b1; multi=3'd4; end
        3'd5: if (f7==7'h00 && rr2==5'd0) begin valid=1'b1; multi=3'd5; end
        default: ;
      endcase
    end
  end

  // ---------------- multi-cycle FSM ---------------------------------------
  logic [2:0]  state;              // 0 idle, 1 mac, 2 rq, 3 exp, 4 rcp, 5 sqrt
  logic [4:0]  cnt;
  logic [127:0] acc_v, acc_v_next;
  logic [31:0]  acc_s, acc_s_next;
  logic [31:0]  divd, quo, divisor;
  logic [32:0]  rem;
  logic [31:0]  op_v, res_v, one_v;
  logic         started, mem_busy;

  wire last_mac = (cnt==4'd3);
  wire last_rq  = (cnt==4'd3);
  wire last_exp = (cnt==4'd15);
  wire last_rcp = (cnt==5'd31);
  wire last_sqrt= (cnt==5'd31) || (started && one_v==32'h0);

  // one step of each multi-cycle operation
  always_comb begin
    acc_v_next = acc_v;
    acc_s_next = acc_s;
    if (state==3'd1) begin
      integer dot;
      dot = 0;
      for (integer i=0; i<16; i=i+1)
        dot = dot + $signed(vreg[vs1][8*i +: 8]) * $signed(vreg[(vs2+cnt)&4'hf][8*i +: 8]);
      acc_v_next[32*cnt +: 32] = acc_v[32*cnt +: 32] + dot[31:0];
    end else if (state==3'd2) begin
      logic signed [31:0] w, m;
      logic signed [63:0] p;
      logic signed [127:0] pe, y;
      logic [7:0] yb;
      logic [5:0] S;
      logic signed [127:0] rnd;
      S = pcpi_rs2[5:0];
      m = $signed(pcpi_rs1);
      rnd = (S!=0) ? (128'd1 << (S-1)) : 128'd0;
      w = $signed(vreg[vs][32*cnt +: 32]);
      p = w * m;
      pe = {{64{p[63]}}, p};
      y = (pe + rnd) >>> S;
      yb = sat8_x(y);
      if (rq_r && $signed(yb) < 0) yb = 8'd0;
      acc_v_next[8*(4*k+cnt) +: 8] = yb;
    end else if (state==3'd3) begin
      integer d;
      d = $signed(pcpi_rs1) - $signed(vreg[vs][8*cnt +: 8]);
      if (d<0) d=0;
      if (d>255) d=255;
      acc_v_next[8*cnt +: 8] = exp_lut(d[7:0]);
    end else if (state==3'd4) begin
      logic [32:0] r;
      r = {rem[31:0], divd[31]};
      if (r >= {1'b0, divisor}) begin
        r = r - {1'b0, divisor};
        acc_s_next = {quo[30:0], 1'b1};
      end else begin
        acc_s_next = {quo[30:0], 1'b0};
      end
      // r is saved separately below
    end else if (state==3'd5) begin
      acc_s_next = res_v;
      if (!started) begin
        if (one_v > op_v) acc_s_next = one_v >> 2;
      end
    end
  end

  wire multi_last = (state==3'd1 && last_mac) || (state==3'd2 && last_rq) ||
                    (state==3'd3 && last_exp) || (state==3'd4 && last_rcp) ||
                    (state==3'd5 && last_sqrt);
  wire ready_simple = (state==3'd0) && pcpi_valid && ours && valid && !is_mem && (multi==3'd0);
  wire ready_multi  = multi_last;
  wire ready_mem    = mem_busy && pcpi_valid;
  wire ready        = ready_simple || ready_multi || ready_mem;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state<=3'd0; cnt<=5'd0; mem_busy<=1'b0;
      acc_v<=128'h0; acc_s<=32'h0;
      divd<=32'h0; quo<=32'h0; divisor<=32'h0; rem<=33'h0;
      op_v<=32'h0; res_v<=32'h0; one_v<=32'h0; started<=1'b0;
      for (integer i=0; i<16; i++) vreg[i]<=128'h0;
    end else begin
      if (state==3'd0 && !mem_busy && pcpi_valid && ours && valid) begin
        if (is_mem) begin
          mem_busy<=1'b1;
        end else if (multi!=3'd0) begin
          state<=multi; cnt<=5'd0;
          if (multi==3'd1 || multi==3'd2 || multi==3'd3) acc_v<=vreg[vd];
          else if (multi==3'd4) begin
            divd<=32'h80000000; quo<=32'h0; rem<=33'h0;
            divisor<=pcpi_rs1; acc_s<=32'h0;
          end else begin
            op_v<=pcpi_rs1; res_v<=32'h0; one_v<=32'h40000000; started<=1'b0;
            acc_s<=32'h0;
          end
        end else if (vd_wr) begin
          vreg[vd]<=vd_data;
        end
      end else if (state!=3'd0) begin
        if (state==3'd1) begin
          if (last_mac) begin vreg[vd]<=acc_v_next; state<=3'd0; end
          else begin acc_v<=acc_v_next; cnt<=cnt+5'd1; end
        end else if (state==3'd2) begin
          if (last_rq) begin vreg[vd]<=acc_v_next; state<=3'd0; end
          else begin acc_v<=acc_v_next; cnt<=cnt+5'd1; end
        end else if (state==3'd3) begin
          if (last_exp) begin vreg[vd]<=acc_v_next; state<=3'd0; end
          else begin acc_v<=acc_v_next; cnt<=cnt+5'd1; end
        end else if (state==3'd4) begin
          logic [32:0] r;
          r = {rem[31:0], divd[31]};
          if (r >= {1'b0, divisor}) begin
            rem <= r - {1'b0, divisor};
            quo <= acc_s_next;
          end else begin
            rem <= r;
            quo <= acc_s_next;
          end
          divd <= {divd[30:0], 1'b0};
          if (cnt==5'd31) state<=3'd0;
          else cnt <= cnt + 5'd1;
        end else if (state==3'd5) begin
          if (last_sqrt) state<=3'd0;
          else begin
            if (!started) begin
              if (one_v > op_v) one_v <= one_v >> 2;
              else started <= 1'b1;
            end
            if (started && one_v!=0) begin
              if (op_v >= res_v + one_v) begin
                op_v <= op_v - res_v - one_v;
                res_v <= (res_v >> 1) + one_v;
              end else begin
                res_v <= res_v >> 1;
              end
              one_v <= one_v >> 2;
            end
            cnt <= cnt + 5'd1;
          end
        end
      end else if (mem_busy && pcpi_valid) begin
        mem_busy<=1'b0;
        if (!is_store && vd_wr) vreg[vd]<=dtcm_b_rdata;
      end
    end
  end

  assign pcpi_ready = ready;
  assign pcpi_wait  = pcpi_valid && ((state==3'd0 && ours && valid && (is_mem || multi!=3'd0)) || state!=3'd0 || mem_busy);
  assign pcpi_wr    = ready_simple ? rs_wr : ((state==3'd4 && last_rcp) || (state==3'd5 && last_sqrt));
  assign pcpi_rd    = ready_simple ? rs_data : ((state==3'd4 && last_rcp) ? ((divisor==32'h0) ? 32'hffffffff : acc_s_next) :
                      ((state==3'd5 && last_sqrt) ? res_v : 32'h0));

  assign dtcm_b_req  = (state==3'd0 && pcpi_valid && ours && valid && is_mem) || (mem_busy && pcpi_valid);
  assign dtcm_b_we   = (state==3'd0 && pcpi_valid && ours && valid && is_mem && is_store);
  assign dtcm_b_addr = mem_addr;
  assign dtcm_b_wdata= vreg[vs];
  assign dtcm_b_wmask= 16'hffff;

  assign trace_vd_valid = (ready_simple && vd_wr) || (ready_multi && (state==3'd1 || state==3'd2 || state==3'd3)) || (ready_mem && vd_wr);
  assign trace_vd_idx   = vd;
  assign trace_vd_data  = ready_simple ? vd_data : (ready_mem ? dtcm_b_rdata : acc_v_next);
endmodule
