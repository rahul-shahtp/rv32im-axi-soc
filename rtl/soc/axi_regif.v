module axi_regif #(
    parameter [1:0] BRESP_VALID = 2'b00,
    parameter [1:0] RRESP_VALID = 2'b00
)(
    input          clk,
    input          rst,

    // AXI-Lite interface
    input   [31:0] awaddr_i,
    input          awvalid_i,
    output         awready_o,

    input   [31:0] wdata_i,
    input   [3:0]  wstrb_i,
    input          wvalid_i,
    output         wready_o,

    output  [1:0]  bresp_o,
    output         bvalid_o,
    input          bready_i,

    input   [31:0] araddr_i,
    input          arvalid_i,
    output         arready_o,

    output  [31:0] rdata_o,
    output  [1:0]  rresp_o,
    output         rvalid_o,
    input          rready_i,

    // Simple register interface
    output        wr_en,
    output [31:0] wr_addr,
    output [31:0] wr_data,
    output [3:0]  wr_strb,
    output        rd_en,
    output [31:0] rd_addr,
    input  [31:0] rd_data
);

    reg        aw_pend;
    reg        w_pend;
    reg [31:0] awaddr_reg;
    reg [3:0]  wstrb_reg;
    reg        bvalid_reg;
    reg        rvalid_reg;
    reg [31:0] rdata_reg;

endmodule 
