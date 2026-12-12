// Top Layer
// Module: Pipeline RISC-V
// Date: 22/9/2026
// Updated: 22/9/2026
//========================================
module pipelined #(
  parameter WIDTH = 32
)(
  input  wire             i_clk,
  input  wire             i_reset,

  output wire [WIDTH-1:0] o_pc_debug,
  output wire             o_insn_vld,
  output wire             o_ctrl,
  output wire             o_mispred,

  output wire [WIDTH-1:0] o_io_ledr,
  output wire [WIDTH-1:0] o_io_ledg,
  output wire [6:0]       o_io_hex0,
  output wire [6:0]       o_io_hex1,
  output wire [6:0]       o_io_hex2,
  output wire [6:0]       o_io_hex3,
  output wire [6:0]       o_io_hex4,
  output wire [6:0]       o_io_hex5,
  output wire [6:0]       o_io_hex6,
  output wire [6:0]       o_io_hex7,
  output wire [WIDTH-1:0] o_io_lcd,
  input  wire [WIDTH-1:0] i_io_sw
);
//==========================================
// Internal Signals
  
  wire [WIDTH-1:0]  memd;
  wire [WIDTH-1:0]  memd_misaligned;
  wire [WIDTH-1:0]  q_addr;
  wire [WIDTH-1:0]  q_addradd1;
  wire [WIDTH-1:0]  dmem_addr;
  wire              memwrite;
  wire [6:0]        hex_temp [0:7];
  wire [WIDTH-1:0]  load_ledr;
  wire [WIDTH-1:0]  load_ledg;
  wire [WIDTH-1:0]  load_lcd;
  wire [WIDTH-1:0]  load_hex7seg_0to3;
  wire [WIDTH-1:0]  load_hex7seg_4to7;
  wire [WIDTH-1:0]  load_switches;
//==========================================

  pipeline_core #(
    .WIDTH(WIDTH)
  ) core (
    .clk_i(i_clk),
    .rst_i(~i_reset),
    .pc_debug_o(o_pc_debug),
    .insn_vld_o(o_insn_vld),
    .ctrl_o(o_ctrl),
    .mispred_o(o_mispred),
    .memd_o(memd),
    .memd_misaligned_o(memd_misaligned),
    .q_addr_i(q_addr | load_ledr | load_ledg | load_hex7seg_0to3 | load_hex7seg_4to7 | load_lcd | load_switches),
    .q_addradd1_i(q_addradd1),
    .dmem_addr_o(dmem_addr),
    .memwrite_o(memwrite)
  );

  // Dmem and IO Modules
  dmem datamem (
    .addr_i(dmem_addr),
    .clk_i(i_clk),
    .rst_i(~i_reset),
    .d_i(memd),
    .d_misaligned_i(memd_misaligned),
    .memwrite_i(memwrite),
    .q_addr_o(q_addr),
    .q_addradd1_o(q_addradd1)
  );

  ledr redled (
    .clk_i(i_clk),
    .rst_i(~i_reset),
    .memwrite_i(memwrite),
    .addr_i(dmem_addr),
    .d_i(memd),
    .d_o(o_io_ledr),
    .load_ledr(load_ledr)
  );
  
  ledg greenled (
    .clk_i(i_clk),
    .rst_i(~i_reset),
    .memwrite_i(memwrite),
    .addr_i(dmem_addr),
    .d_i(memd),
    .d_o(o_io_ledg),
    .load_ledg(load_ledg) 
  );
   
  
  assign o_io_hex0 = hex_temp[0];
  assign o_io_hex1 = hex_temp[1];
  assign o_io_hex2 = hex_temp[2];
  assign o_io_hex3 = hex_temp[3];
  assign o_io_hex4 = hex_temp[4];
  assign o_io_hex5 = hex_temp[5];
  assign o_io_hex6 = hex_temp[6];
  assign o_io_hex7 = hex_temp[7];
  hex7seg sev_segled (
    .clk_i(i_clk),
    .rst_i(~i_reset),
    .memwrite_i(memwrite),
    .addr_i(dmem_addr),
    .d_i(memd),
    .d_o(hex_temp),
    .load_hex7seg_0to3(load_hex7seg_0to3),
    .load_hex7seg_4to7(load_hex7seg_4to7)
  );

  lcd u_lcd (
    .clk_i(i_clk),
    .rst_i(~i_reset),
    .memwrite_i(memwrite),
    .addr_i(dmem_addr),
    .d_i(memd),
    .d_o(o_io_lcd),
    .load_lcd(load_lcd)    
  );

  switches sw (
    .addr_i(dmem_addr),
    .d_i(i_io_sw),
    .load_switches(load_switches)
  );

endmodule