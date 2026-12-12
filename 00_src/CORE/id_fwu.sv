// Forwarding unit (ID forwarding)
// Module: Forwarding Unit
// 22/11/2026
//=====================================
module id_fwu (
  input logic [4:0] if_id_rs1,
  input logic [4:0] if_id_rs2,

  input logic [4:0] id_ex_rd,
  input logic [4:0] ex_mem_rd,
  input logic [4:0] mem_wb_rd,

  input logic id_ex_regwrite,
  input logic ex_mem_regwrite,
  input logic mem_wb_regwrite,
  input logic id_ex_memread,
  input logic ex_mem_memread,

  output logic [1:0] forward_a,       // r1
  output logic [1:0] forward_b        // r2
);

  // Only forward if not load or x0
  wire id_ex_en;
  wire ex_mem_en;
  wire mem_wb_en;
  assign id_ex_en   = id_ex_regwrite  & ~id_ex_memread  & (|id_ex_rd);
  assign ex_mem_en  = ex_mem_regwrite & ~ex_mem_memread & (|ex_mem_rd);
  assign mem_wb_en  = mem_wb_regwrite & (|mem_wb_rd);

  wire a1_condition;
  wire a2_condition;
  wire a3_condition;
  wire b1_condition;
  wire b2_condition;
  wire b3_condition;

  assign a1_condition = &(~(id_ex_rd ^ if_id_rs1)) & id_ex_en;  // rd = rs1
  assign a2_condition = &(~(ex_mem_rd ^ if_id_rs1)) & ex_mem_en;
  assign a3_condition = &(~(mem_wb_rd ^ if_id_rs1)) & mem_wb_en;

  assign b1_condition = &(~(id_ex_rd ^ if_id_rs2)) & id_ex_en;  // rd = rs2
  assign b2_condition = &(~(ex_mem_rd ^ if_id_rs2)) & ex_mem_en;
  assign b3_condition = &(~(mem_wb_rd ^ if_id_rs2)) & mem_wb_en;

  always_comb begin
    forward_a[0] = a1_condition | (~a2_condition & a3_condition); // Karnaugh map simplification
    forward_a[1] = ~a1_condition & (a2_condition | a3_condition);
    forward_b[0] = b1_condition | (~b2_condition & b3_condition);
    forward_b[1] = ~b1_condition & (b2_condition | b3_condition);
  end
endmodule