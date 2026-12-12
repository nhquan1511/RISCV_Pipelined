// Forwarding Unit (EX forwarding)
// Module: Forwarding Unit
// 25/10/2026
//=====================================
module ex_fwu (
  input   logic [4:0]  id_ex_rs1,
  input   logic [4:0]  id_ex_rs2,
  input   logic [4:0]  ex_mem_rd,
  input   logic [4:0]  mem_wb_rd,

  input   logic        ex_mem_regwrite,
  input   logic        mem_wb_regwrite,
  input   logic        ex_mem_memread,

  output  logic [1:0]  forward_a,       // r1
  output  logic [1:0]  forward_b        // r2
);

  // Only forward if not load or x0
  wire ex_mem_en;
  wire mem_wb_en;
  assign ex_mem_en= ex_mem_regwrite & ~ex_mem_memread & (|ex_mem_rd); 
  assign mem_wb_en= mem_wb_regwrite & (|mem_wb_rd);                       

  wire a1_condition;
  wire a2_condition;
  wire b1_condition;
  wire b2_condition;
  assign a1_condition = &(~(ex_mem_rd ^ id_ex_rs1)) & ex_mem_en;  // rd = rs1
  assign a2_condition = &(~(mem_wb_rd ^ id_ex_rs1)) & mem_wb_en;  // rd = rs1
  assign b1_condition = &(~(ex_mem_rd ^ id_ex_rs2)) & ex_mem_en;  // rd = rs2
  assign b2_condition = &(~(mem_wb_rd ^ id_ex_rs2)) & mem_wb_en;  // rd = rs2

  always_comb begin
    forward_a[0] = a1_condition;  
    forward_a[1] = a2_condition & ~a1_condition;
    forward_b[0] = b1_condition;
    forward_b[1] = b2_condition & ~b1_condition;
  end
endmodule