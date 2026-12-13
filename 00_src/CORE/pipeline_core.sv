// Pipeline Core (Without Dmem)
// Module: RISC-V Pipeline Core
// Date: 20/9/2026
// Updated: 20/9/2026
//==============================================
module pipeline_core #(
  parameter WIDTH = 32
)(
  input   wire             clk_i,
  input   wire             rst_i,

  // Debug Interface
  output  wire [WIDTH-1:0] pc_debug_o,
  output  wire             insn_vld_o,  // Not 
  output  wire             ctrl_o,
  output  wire             mispred_o,

  // Dmem and IO Interface
  output  wire [WIDTH-1:0] memd_o,
  output  wire [WIDTH-1:0] memd_misaligned_o,
  input   wire [WIDTH-1:0] q_addr_i,
  input   wire [WIDTH-1:0] q_addradd1_i,

  output  wire [WIDTH-1:0] dmem_addr_o,
  output  wire             memwrite_o
);

//=================================================
// Internal Signals

  // IF Stage Signals
  wire [WIDTH-1:0] next_pc;
  wire             stall;
  
  // ID Stage Signals
  wire [1:0]       aluop;
  wire             memread;
  wire             memwrite;
  wire             regwrite;
  wire             immsel       [0:4];
  wire             branchsel    [0:2];
  wire             if_flush;
  wire [WIDTH-1:0] d_regfile;
  wire [WIDTH-1:0] r1_regfile;
  wire [WIDTH-1:0] r2_regfile;
  wire [1:0]       id_forward_a;       // r1
  wire [1:0]       id_forward_b;       // r2
  wire             en;                   // Branch Enable
  wire [WIDTH-1:0] temp_pcaddimm;
  wire [WIDTH-1:0] temp_rs1addimm;
  wire [WIDTH-1:0] y1;
  wire [WIDTH-1:0] temp1_i      [0:1];   // Branch Mux 1 inputs
  wire [WIDTH-1:0] temp2_i      [0:1];   // Branch Mux 2 inputs
 
  // EX Stage Signals
  wire [1:0]       ex_forward_a;            // Forwarding Mux 1 select
  wire [1:0]       ex_forward_b;            // Forwarding Mux 2 select
  wire [WIDTH-1:0] temp1_o      [0:3];   // Forwarding Mux 1 inputs
  wire [WIDTH-1:0] temp2_o      [0:3];   // Forwarding Mux 2 inputs
  wire [WIDTH-1:0] r1_forwarded;
  wire [WIDTH-1:0] r2_forwarded;
  wire [WIDTH-1:0] temp_ui      [0:1];   // Upper Mux inputs
  wire [WIDTH-1:0] temp_alusrc1 [0:1];   // ALU Src1 Mux inputs
  wire [WIDTH-1:0] temp_alusrc2 [0:1];   // ALU Src2 Mux inputs
  wire [WIDTH-1:0] ui;
  wire [WIDTH-1:0] r1_alu;
  wire [WIDTH-1:0] r2_alu;

  // MEM Stage Signals
  wire [WIDTH-1:0] mem_wb_pc_debug;  // Debug PC from MEM/WB pipeline register

  // WB Stage Signals
  wire [WIDTH-1:0] temp_wb1     [0:1];   // WB Mux 1 inputs
  wire [WIDTH-1:0] temp_wb2     [0:1];   // WB Mux 2 inputs
  wire [WIDTH-1:0] wb1;


//===================================================
  // Pipeline Registers

  import pipeline_pkg::*;

  if_id_t  if_id_q,  if_id_d;
  id_ex_t  id_ex_q,  id_ex_d;
  ex_mem_t ex_mem_q, ex_mem_d;
  mem_wb_t mem_wb_q, mem_wb_d;

  always_ff @(posedge clk_i or posedge rst_i) begin
    if (rst_i) begin
        if_id_q  <= '0;
        id_ex_q  <= '0;
        ex_mem_q <= '0;
        mem_wb_q <= '0;
    end
    else begin
        if (~stall) begin
          if (if_flush) begin
            if_id_q <= '0;             
          end
          else begin
            if_id_q <= if_id_d;
          end
        end
        id_ex_q  <= id_ex_d;
        ex_mem_q <= ex_mem_d;
        mem_wb_q <= mem_wb_d;
    end
  end
  
//=================================================
// IF Stage

  pc #(
    .WIDTH(WIDTH)
  ) pc (
    .next_pc_i(next_pc),
    .clk_i(clk_i),
    .rst_i(rst_i),
    .pc_o(if_id_d.pc),
    .stall_i(stall)
  );

  imem instrmem (
    .addr_i(if_id_d.pc),
    .instr_o(if_id_d.instr)
  );

  add_subtract #(
    .WIDTH(WIDTH)
  ) pcadd4 (
    .a_i(if_id_d.pc),
    .b_i(32'd4),
    .mode_i(1'b0),
    .s_o(if_id_d.pcadd4),
    .cout_o(),
    .overflow_o()
  );

  assign if_id_d.insn_vld = 1'b1;  // Instruction is valid in IF stage

//=================================================
// ID Stage

  
  assign if_flush = (en & branchsel[0]) | branchsel[1] | branchsel[2];  // Flush IF stage for Branch and Jump instructions (Asssuming no branch prediction)

  register_file #(
    .WIDTH(WIDTH)
  ) regfile (
    .clk_i(clk_i),
    .rst_i(rst_i),
    .rd_i(mem_wb_q.rd),
    .d_i(d_regfile),
    .wr_i(mem_wb_q.regwrite),
    .rs1_i(if_id_q.instr[19:15]),  // Need for forwarding logic
    .rs2_i(if_id_q.instr[24:20]),  // Need for forwarding logic
    .r1_o(r1_regfile),  
    .r2_o(r2_regfile)   
  );   
  
  id_fwu id_fwu (
    .if_id_rs1(if_id_q.instr[19:15]),
    .if_id_rs2(if_id_q.instr[24:20]),

    .id_ex_rd(id_ex_q.rd),
    .ex_mem_rd(ex_mem_q.rd),
    .mem_wb_rd(mem_wb_q.rd),
    .id_ex_regwrite(id_ex_q.regwrite),
    .ex_mem_regwrite(ex_mem_q.regwrite),
    .mem_wb_regwrite(mem_wb_q.regwrite),
    .id_ex_memread(id_ex_q.memread),
    .ex_mem_memread(ex_mem_q.memread),

    .forward_a(id_forward_a),       // r1
    .forward_b(id_forward_b)        // r2
  );

  always_comb begin
    case (id_forward_a)
      2'b00: id_ex_d.r1 = r1_regfile;
      2'b01: id_ex_d.r1 = ex_mem_d.alu_result;
      2'b10: id_ex_d.r1 = ex_mem_q.memread ? mem_wb_d.load_data : ex_mem_q.alu_result;
      2'b11: id_ex_d.r1 = d_regfile;
      default: id_ex_d.r1 = r1_regfile;
    endcase
    case (id_forward_b)
      2'b00: id_ex_d.r2 = r2_regfile;
      2'b01: id_ex_d.r2 = ex_mem_d.alu_result;
      2'b10: id_ex_d.r2 = ex_mem_q.memread ? mem_wb_d.load_data : ex_mem_q.alu_result;
      2'b11: id_ex_d.r2 = d_regfile;
      default: id_ex_d.r2 = r2_regfile;
    endcase
  end

  hdu hazard_detection_unit (
    .id_ex_memread(id_ex_q.memread),
    .id_ex_rd(id_ex_q.rd),
    .if_id_rs1(if_id_q.instr[19:15]),
    .if_id_rs2(if_id_q.instr[24:20]),
    .stall(stall)
  );

  controlunit cu (
    .opcode_i(if_id_q.instr[6:0]),
    .aluop_o(aluop),
    .memread_o(memread),
    .memwrite_o(memwrite),
    .wb_o(id_ex_d.wb),
    .alusrc1_o(id_ex_d.alusrc1),
    .alusrc2_o(id_ex_d.alusrc2),
    .regwrite_o(regwrite),
    .immsel_o(immsel),
    .branchsel_o(branchsel),
    .uppersel_o(id_ex_d.uppersel)
  );

  // NOP insertion for load-use hazard
  assign id_ex_d.memread  = memread  & ~stall;
  assign id_ex_d.memwrite = memwrite & ~stall;
  assign id_ex_d.regwrite = regwrite & ~stall;

  aluctrl aluctrl (
    .aluop_i(aluop),
    .funct3_i(if_id_q.instr[14:12]),
    .funct7_i(if_id_q.instr[31:25]),
    .aluctrl_o(id_ex_d.aluctrl)
  );

  immgen #(
    .WIDTH(WIDTH)
  ) immgen (
    .instr_i(if_id_q.instr),
    .immsel_i(immsel),
    .imm_o(id_ex_d.imm)
  );

  
// Branch Unit
  branchunit #(
    .WIDTH(WIDTH)
  ) branchu (
    .funct3_i(if_id_q.instr[14:12]),
    .r1_i(id_ex_d.r1),
    .r2_i(id_ex_d.r2),
    .en_o(en)
  );

  add_subtract #(
    .WIDTH(WIDTH)
  ) pcaddimm (
    .a_i(if_id_q.pc),
    .b_i(id_ex_d.imm),
    .mode_i(1'b0),
    .s_o(temp_pcaddimm),
    .cout_o(),
    .overflow_o()
  ); 

  add_subtract #(
    .WIDTH(WIDTH)
  ) rs1addimm (
    .a_i(id_ex_d.r1),
    .b_i(id_ex_d.imm),
    .mode_i(1'b0),
    .s_o(temp_rs1addimm),
    .cout_o(),
    .overflow_o()
  );

  assign temp1_i[0] = if_id_d.pcadd4; // For Fetching Next PC
  assign temp1_i[1] = temp_pcaddimm;
  mux_21 branchmux1(
    .i_i(temp1_i),
    .s_i((en & branchsel[0]) | branchsel[1]),  // Branch and Jump instructions  
    .y_o(y1)
  );

  assign temp2_i[0] = y1;
  assign temp2_i[1] = temp_rs1addimm;
  mux_21 branchmux2(
    .i_i(temp2_i),
    .s_i(branchsel[2]),
    .y_o(next_pc)
  );

  // Preserve data
  assign id_ex_d.rd = if_id_q.instr[11:7];
  assign id_ex_d.rs1 = if_id_q.instr[19:15];
  assign id_ex_d.rs2 = if_id_q.instr[24:20];
  assign id_ex_d.pc = if_id_q.pc;
  assign id_ex_d.pcadd4 = if_id_q.pcadd4;         // For Jump instruction
  assign id_ex_d.funct3 = if_id_q.instr[14:12];

  // Debug Signals
  assign id_ex_d.insn_vld = if_id_q.insn_vld & ~stall;
  assign id_ex_d.ctrl = branchsel[0] | branchsel[1] | branchsel[2];
  assign id_ex_d.mispred = (en & branchsel[0]) | branchsel[1] | branchsel[2];  // Assuming no branch prediction
//=================================================
// EX Stage

  ex_fwu ex_fwu (
    .id_ex_rs1(id_ex_q.rs1),
    .id_ex_rs2(id_ex_q.rs2),
    .ex_mem_rd(ex_mem_q.rd),
    .mem_wb_rd(mem_wb_q.rd),
    .ex_mem_regwrite(ex_mem_q.regwrite),
    .mem_wb_regwrite(mem_wb_q.regwrite),
    .ex_mem_memread(ex_mem_q.memread),
    .forward_a(ex_forward_a),
    .forward_b(ex_forward_b)
  );

  assign temp1_o[0] = id_ex_q.r1;
  assign temp1_o[1] = ex_mem_q.alu_result;
  assign temp1_o[2] = d_regfile;
  assign temp1_o[3] = 32'b0;
  mux_41 forwarding1 (
    .i_i(temp1_o),
    .s_i(ex_forward_a),
    .y_o(r1_forwarded)
  );

  assign temp2_o[0] = id_ex_q.r2;
  assign temp2_o[1] = ex_mem_q.alu_result;
  assign temp2_o[2] = d_regfile;
  assign temp2_o[3] = 32'b0;
  mux_41 forwarding2 (
    .i_i(temp2_o),
    .s_i(ex_forward_b),
    .y_o(r2_forwarded)
  );

  assign temp_ui[0] = id_ex_q.pc;
  assign temp_ui[1] = 32'b0;
  mux_21 u_ui (
    .i_i(temp_ui),
    .s_i(id_ex_q.uppersel),
    .y_o(ui)
  );

  assign temp_alusrc1[0] = r1_forwarded;
  assign temp_alusrc1[1] = ui;
  mux_21 u_alusrc1 (
    .i_i(temp_alusrc1),
    .s_i(id_ex_q.alusrc1),
    .y_o(r1_alu)
  );

  assign temp_alusrc2[0] = r2_forwarded;
  assign temp_alusrc2[1] = id_ex_q.imm;
  mux_21 u_alusrc2 (
    .i_i(temp_alusrc2),
    .s_i(id_ex_q.alusrc2),
    .y_o(r2_alu)
  );

  alu #(
    .WIDTH(WIDTH)
  ) alu (
    .r1_i(r1_alu),
    .r2_i(r2_alu),
    .aluctrl_i(id_ex_q.aluctrl),
    .result_o(ex_mem_d.alu_result)
  );

  // Preserve data
  assign ex_mem_d.r2 = r2_forwarded;
  assign ex_mem_d.rd = id_ex_q.rd;
  assign ex_mem_d.pcadd4 = id_ex_q.pcadd4;
  assign ex_mem_d.funct3 = id_ex_q.funct3;
  assign ex_mem_d.memread = id_ex_q.memread;
  assign ex_mem_d.memwrite = id_ex_q.memwrite;
  assign ex_mem_d.regwrite = id_ex_q.regwrite;
  assign ex_mem_d.wb = id_ex_q.wb;

  // Debug Signals
  assign ex_mem_d.pc = id_ex_q.pc;
  assign ex_mem_d.insn_vld = id_ex_q.insn_vld;
  assign ex_mem_d.ctrl = id_ex_q.ctrl;
  assign ex_mem_d.mispred = id_ex_q.mispred;
//=================================================
// MEM Stage 

  lsu #(
    .WIDTH(WIDTH)
  ) u_lsu (
    .funct3(ex_mem_q.funct3),
    .addr_i(ex_mem_q.alu_result),
    .memread_i(ex_mem_q.memread),
    .store_d_i(ex_mem_q.r2),
    .q_addr_i(q_addr_i),
    .q_addradd1_i(q_addradd1_i),
    .memd_o(memd_o),
    .memd_misaligned_o(memd_misaligned_o),
    .wb_d_o(mem_wb_d.load_data)
  );

  assign dmem_addr_o = ex_mem_q.alu_result;
  assign memwrite_o = ex_mem_q.memwrite;

  // Preserve data
  assign mem_wb_d.alu_result = ex_mem_q.alu_result;
  assign mem_wb_d.rd = ex_mem_q.rd;
  assign mem_wb_d.pcadd4 = ex_mem_q.pcadd4;
  assign mem_wb_d.regwrite = ex_mem_q.regwrite;
  assign mem_wb_d.wb = ex_mem_q.wb;

  // Debug Signals
  assign mem_wb_d.pc = ex_mem_q.pc;
  assign mem_wb_pc_debug = ex_mem_q.pc;           // Debug PC from MEM/WB pipeline register
  assign mem_wb_d.insn_vld = ex_mem_q.insn_vld;
  assign mem_wb_d.ctrl = ex_mem_q.ctrl;
  assign mem_wb_d.mispred = ex_mem_q.mispred;
//=================================================
// WB Stage

  assign temp_wb1[0] = mem_wb_q.alu_result;
  assign temp_wb1[1] = mem_wb_q.load_data;
  mux_21 wbmux1 (
    .i_i(temp_wb1),
    .s_i(mem_wb_q.wb[0]),
    .y_o(wb1)
  );

  assign temp_wb2[0] = wb1;
  assign temp_wb2[1] = mem_wb_q.pcadd4;
  mux_21 wbmux2 (
    .i_i(temp_wb2),
    .s_i(mem_wb_q.wb[1]),
    .y_o(d_regfile)
  );

  assign pc_debug_o = mem_wb_q.pc;
  assign insn_vld_o = mem_wb_q.insn_vld;
  assign ctrl_o = mem_wb_q.ctrl;
  assign mispred_o = mem_wb_q.mispred;
  
endmodule


