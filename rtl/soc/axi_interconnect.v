module axi_interconnect (
    // Master interface
    input  [31:0] m_awaddr,
    input         m_awvalid,
    output        m_awready,
    input  [31:0] m_wdata,
    input  [3:0]  m_wstrb,
    input         m_wvalid,
    output        m_wready,
    output [1:0]  m_bresp,
    output        m_bvalid,
    input         m_bready,
    input  [31:0] m_araddr,
    input         m_arvalid,
    output        m_arready,
    output [31:0] m_rdata,
    output [1:0]  m_rresp,
    output        m_rvalid,
    input         m_rready,

    //RAM slave
    output [31:0] ram_awaddr,
    output        ram_awvalid,
    input         ram_awready,
    output [31:0] ram_wdata,
    output [3:0]  ram_wstrb,
    output        ram_wvalid,
    input         ram_wready,
    input  [1:0]  ram_bresp,
    input         ram_bvalid,
    output        ram_bready,
    output [31:0] ram_araddr,
    output        ram_arvalid,
    input         ram_arready,
    input  [31:0] ram_rdata,
    input  [1:0]  ram_rresp,
    input         ram_rvalid,
    output        ram_rready,

    // UART slave
    output [31:0] uart_awaddr,
    output        uart_awvalid,
    input         uart_awready,
    output [31:0] uart_wdata,
    output [3:0]  uart_wstrb,
    output        uart_wvalid,
    input         uart_wready,
    input  [1:0]  uart_bresp,
    input         uart_bvalid,
    output        uart_bready,
    output [31:0] uart_araddr,
    output        uart_arvalid,
    input         uart_arready,
    input  [31:0] uart_rdata,
    input  [1:0]  uart_rresp,
    input         uart_rvalid,
    output        uart_rready,

    // TIMER slave
    output [31:0] timer_awaddr,
    output        timer_awvalid,
    input         timer_awready,
    output [31:0] timer_wdata,
    output [3:0]  timer_wstrb,
    output        timer_wvalid,
    input         timer_wready,
    input  [1:0]  timer_bresp,
    input         timer_bvalid,
    output        timer_bready,
    output [31:0] timer_araddr,
    output        timer_arvalid,
    input         timer_arready,
    input  [31:0] timer_rdata,
    input  [1:0]  timer_rresp,
    input         timer_rvalid,
    output        timer_rready,

    // GPIO slave
    output [31:0] gpio_awaddr,
    output        gpio_awvalid,
    input         gpio_awready,
    output [31:0] gpio_wdata,
    output [3:0]  gpio_wstrb,
    output        gpio_wvalid,
    input         gpio_wready,
    input  [1:0]  gpio_bresp,
    input         gpio_bvalid,
    output        gpio_bready,
    output [31:0] gpio_araddr,
    output        gpio_arvalid,
    input         gpio_arready,
    input  [31:0] gpio_rdata,
    input  [1:0]  gpio_rresp,
    input         gpio_rvalid,
    output        gpio_rready,

    // DEFAULT slave
    output [31:0] dflt_awaddr,
    output        dflt_awvalid,
    input         dflt_awready,
    output [31:0] dflt_wdata,
    output [3:0]  dflt_wstrb,
    output        dflt_wvalid,
    input         dflt_wready,
    input  [1:0]  dflt_bresp,
    input         dflt_bvalid,
    output        dflt_bready,
    output [31:0] dflt_araddr,
    output        dflt_arvalid,
    input         dflt_arready,
    input  [31:0] dflt_rdata,
    input  [1:0]  dflt_rresp,
    input         dflt_rvalid,
    output        dflt_rready
);

    wire aw_ram   = (m_awaddr[31:16] == 16'h8000) || (m_awaddr[31:16] == 16'h0000);
    wire aw_uart  = (m_awaddr[31:12] == 20'h10000);
    wire aw_timer = (m_awaddr[31:12] == 20'h10001);
    wire aw_gpio  = (m_awaddr[31:12] == 20'h10002);
    wire aw_dflt  = !(aw_ram || aw_uart || aw_timer || aw_gpio);

    wire ar_ram   = (m_araddr[31:16] == 16'h8000) || (m_araddr[31:16] == 16'h0000);
    wire ar_uart  = (m_araddr[31:12] == 20'h10000);
    wire ar_timer = (m_araddr[31:12] == 20'h10001);
    wire ar_gpio  = (m_araddr[31:12] == 20'h10002);
    wire ar_dflt  = !(ar_ram || ar_uart || ar_timer || ar_gpio);

    assign ram_awaddr   = m_awaddr;
    assign ram_awvalid  = m_awvalid && aw_ram;
    assign ram_wdata    = m_wdata;
    assign ram_wstrb    = m_wstrb;
    assign ram_wvalid   = m_wvalid && aw_ram;
    assign ram_bready   = m_bready;
    assign ram_araddr   = m_araddr;
    assign ram_arvalid  = m_arvalid && ar_ram;
    assign ram_rready   = m_rready;

    assign uart_awaddr  = m_awaddr;
    assign uart_awvalid = m_awvalid && aw_uart;
    assign uart_wdata   = m_wdata;
    assign uart_wstrb   = m_wstrb;
    assign uart_wvalid  = m_wvalid && aw_uart;
    assign uart_bready  = m_bready;
    assign uart_araddr  = m_araddr;
    assign uart_arvalid = m_arvalid && ar_uart;
    assign uart_rready  = m_rready;

    assign timer_awaddr  = m_awaddr;
    assign timer_awvalid = m_awvalid && aw_timer;
    assign timer_wdata   = m_wdata;
    assign timer_wstrb   = m_wstrb;
    assign timer_wvalid  = m_wvalid && aw_timer;
    assign timer_bready  = m_bready;
    assign timer_araddr  = m_araddr;
    assign timer_arvalid = m_arvalid && ar_timer;
    assign timer_rready  = m_rready;

    assign gpio_awaddr  = m_awaddr;
    assign gpio_awvalid = m_awvalid && aw_gpio;
    assign gpio_wdata   = m_wdata;
    assign gpio_wstrb   = m_wstrb;
    assign gpio_wvalid  = m_wvalid && aw_gpio;
    assign gpio_bready  = m_bready;
    assign gpio_araddr  = m_araddr;
    assign gpio_arvalid = m_arvalid && ar_gpio;
    assign gpio_rready  = m_rready;

    assign dflt_awaddr  = m_awaddr;
    assign dflt_awvalid = m_awvalid && aw_dflt;
    assign dflt_wdata   = m_wdata;
    assign dflt_wstrb   = m_wstrb;
    assign dflt_wvalid  = m_wvalid && aw_dflt;
    assign dflt_bready  = m_bready;
    assign dflt_araddr  = m_araddr;
    assign dflt_arvalid = m_arvalid && ar_dflt;
    assign dflt_rready  = m_rready;

    // Ready mux
    assign m_awready = aw_ram   ? ram_awready   :
                       aw_uart  ? uart_awready  :
                       aw_timer ? timer_awready :
                       aw_gpio  ? gpio_awready  : dflt_awready;

    assign m_wready  = aw_ram   ? ram_wready   :
                       aw_uart  ? uart_wready  :
                       aw_timer ? timer_wready :
                       aw_gpio  ? gpio_wready  : dflt_wready;

    assign m_arready = ar_ram   ? ram_arready   :
                       ar_uart  ? uart_arready  :
                       ar_timer ? timer_arready :
                       ar_gpio  ? gpio_arready  : dflt_arready;

    // Response mux
    assign m_bvalid = ram_bvalid | uart_bvalid | timer_bvalid | gpio_bvalid | dflt_bvalid;

    assign m_bresp  = ram_bvalid   ? ram_bresp   :
                      uart_bvalid  ? uart_bresp  :
                      timer_bvalid ? timer_bresp :
                      gpio_bvalid  ? gpio_bresp  : dflt_bresp;

    assign m_rvalid = ram_rvalid | uart_rvalid | timer_rvalid | gpio_rvalid | dflt_rvalid;
    
    assign m_rdata  = ram_rvalid   ? ram_rdata   :
                      uart_rvalid  ? uart_rdata  :
                      timer_rvalid ? timer_rdata :
                      gpio_rvalid  ? gpio_rdata  : dflt_rdata;

    assign m_rresp  = ram_rvalid   ? ram_rresp   :
                      uart_rvalid  ? uart_rresp  :
                      timer_rvalid ? timer_rresp :
                      gpio_rvalid  ? gpio_rresp  : dflt_rresp;

endmodule