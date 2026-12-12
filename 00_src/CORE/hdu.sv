// Hazard Detection Unit
// Module: Hazard Detection Unit
// 29/10/2026
//=====================================
module hdu (
  input   logic       id_ex_memread,     // Instruction in EX stage is a load instruction
  input   logic [4:0] id_ex_rd,          
  input   logic [4:0] if_id_rs1,
  input   logic [4:0] if_id_rs2,
  output  logic       stall
);

  wire condition_1;
  wire condition_2;
  assign condition_1 = &(~(if_id_rs1 ^ id_ex_rd)) & id_ex_memread;
  assign condition_2 = &(~(if_id_rs2 ^ id_ex_rd)) & id_ex_memread;

  always_comb begin
    stall = condition_1 | condition_2;
  end
endmodule