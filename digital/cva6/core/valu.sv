// VALU: packed-SIMD unit for the five mandatory custom-0 instructions.
// Stage 1 uses SEW = 32, so a 64-bit register holds two independent lanes.
module valu #(
    parameter config_pkg::cva6_cfg_t CVA6Cfg = config_pkg::cva6_cfg_empty,
    parameter type fu_data_t = logic
) (
    input  fu_data_t fu_data_i,
    output logic [CVA6Cfg.XLEN-1:0] result_o
);
  logic [31:0] a0, a1, b0, b1, r0, r1;
  assign a0 = fu_data_i.operand_a[31:0];
  assign a1 = fu_data_i.operand_a[63:32];
  assign b0 = fu_data_i.operand_b[31:0];
  assign b1 = fu_data_i.operand_b[63:32];
  always_comb begin
    r0 = 32'h0;
    r1 = 32'h0;
    unique case (fu_data_i.operation)
      ariane_pkg::ADD:  begin r0 = a0 + b0; r1 = a1 + b1; end
      ariane_pkg::SUB:  begin r0 = a0 - b0; r1 = a1 - b1; end
      ariane_pkg::ANDL: begin r0 = a0 & b0; r1 = a1 & b1; end
      ariane_pkg::ORL:  begin r0 = a0 | b0; r1 = a1 | b1; end
      ariane_pkg::XORL: begin r0 = a0 ^ b0; r1 = a1 ^ b1; end
      default: begin r0 = 32'h0; r1 = 32'h0; end
    endcase
  end
  assign result_o = {r1, r0};
endmodule
