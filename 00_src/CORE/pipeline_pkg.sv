package pipeline_pkg;

  // IF/ID Register
  typedef struct packed{
    logic [31:0] pc;
    logic [31:0] pcadd4;
    logic [31:0] instr;

    // Debug Signals
    logic        insn_vld;
  } if_id_t;

  // ID/EX Register
  typedef struct packed {
    logic [31:0]  r1;
    logic [31:0]  r2;
    logic [31:0]  imm;

    // Preserve data
    logic [4:0]   rd;       // For WB and forwarding
    logic [31:0]  pc;       // For U-type instructions
    logic [31:0]  pcadd4;   // For Jump instruction
    logic [2:0]   funct3;   // For LSU

    // Forwarding
    logic [4:0]   rs1;
    logic [4:0]   rs2; 
    
    // Control Signals
    logic         alusrc1;
    logic         alusrc2;
    logic [3:0]   aluctrl;
    logic         uppersel;
    
    logic         memread;
    logic         memwrite;
    logic         regwrite;
    logic [1:0]   wb;

    // Debug Signals
    logic         insn_vld;
    logic         ctrl;
    logic         mispred;
  } id_ex_t;

  // EX/MEM Register
  typedef struct packed {
    logic [31:0] alu_result;
    logic [31:0] r2;

    // Preserve data
    logic [4:0]  rd;           // For WB and forwarding
    logic [31:0] pc;           
    logic [31:0] pcadd4;       // For Jump instruction
    logic [2:0]  funct3;       // For LSU

    // Control Signals
    logic        memread;
    logic        memwrite;
    logic        regwrite;
    logic [1:0]  wb;

    // Debug Signals
    logic        insn_vld;
    logic        ctrl;
    logic        mispred;
  } ex_mem_t;

  // MEM/WB Register
  typedef struct packed {
    logic [31:0] load_data;
    logic [31:0] alu_result;

    // Preserve data
    logic [4:0]  rd;          // WB and forwarding
    logic [31:0] pc;          
    logic [31:0] pcadd4;      // For Jump instruction

    // Control Signals
    logic        regwrite;
    logic [1:0]  wb;

    // Debug Signals
    logic        insn_vld;
    logic        ctrl;
    logic        mispred;
  } mem_wb_t;

endpackage