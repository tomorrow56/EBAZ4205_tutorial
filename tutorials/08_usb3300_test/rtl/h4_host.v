module h4_host(
 (* X_INTERFACE_PARAMETER = "ASSOCIATED_BUSIF s_axi, ASSOCIATED_RESET resetn, FREQ_HZ 60000000" *)
 input wire clk, input wire resetn,
 input wire [31:0] s_axi_awaddr, input wire s_axi_awvalid, output wire s_axi_awready,
 input wire [31:0] s_axi_wdata, input wire [3:0] s_axi_wstrb, input wire s_axi_wvalid, output wire s_axi_wready,
 output wire [1:0] s_axi_bresp, output wire s_axi_bvalid, input wire s_axi_bready,
 input wire [31:0] s_axi_araddr, input wire s_axi_arvalid, output wire s_axi_arready,
 output wire [31:0] s_axi_rdata, output wire [1:0] s_axi_rresp, output wire s_axi_rvalid, input wire s_axi_rready,
 input wire ulpi_dir, ulpi_nxt, output wire ulpi_stp, inout wire [7:0] ulpi_data
);
wire [7:0] drive;

wire [7:0] utmi_data_in;
wire  utmi_txready;
wire  utmi_rxvalid;
wire  utmi_rxactive;
wire  utmi_rxerror;
wire [1:0] utmi_linestate;
wire [7:0] utmi_data_out;
wire  utmi_txvalid;
wire [1:0] utmi_op_mode;
wire [1:0] utmi_xcvrselect;
wire  utmi_termselect;
wire  utmi_dppulldown;
wire  utmi_dmpulldown;
wire own, chirp_stp, normal, ready, failed, link_stp;
wire [7:0] chirp_data;
wire [127:0] diag;
wire [11:0] gap;
wire test_go;
wire [15:0] test_req;
wire [31:0] test_reply;
hs_chirp negotiate(gap,clk,!resetn,utmi_op_mode==2 && utmi_xcvrselect==0,
 ulpi_dir,ulpi_nxt,utmi_linestate,own,chirp_data,chirp_stp,normal,ready,failed,diag);
assign ulpi_data = ulpi_dir ? 8'hzz : drive;
assign ulpi_stp = link_stp;
usbh_host #(.USB_CLK_FREQ(60000000)) u_usbh_host(
 .gap(gap), .test_go(test_go), .test_req(test_req), .test_reply(test_reply), .diag_i(diag), .hs_ready(ready), .hs_failed(failed), .tx_stop(link_stp), .clk_i(clk),
 .rst_i(!resetn),
 .cfg_awvalid_i(s_axi_awvalid),
 .cfg_awaddr_i(s_axi_awaddr),
 .cfg_wvalid_i(s_axi_wvalid),
 .cfg_wdata_i(s_axi_wdata),
 .cfg_wstrb_i(s_axi_wstrb),
 .cfg_bready_i(s_axi_bready),
 .cfg_arvalid_i(s_axi_arvalid),
 .cfg_araddr_i(s_axi_araddr),
 .cfg_rready_i(s_axi_rready),
 .utmi_data_in_i(utmi_data_in),
 .utmi_txready_i(utmi_txready),
 .utmi_rxvalid_i(utmi_rxvalid),
 .utmi_rxactive_i(utmi_rxactive),
 .utmi_rxerror_i(utmi_rxerror),
 .utmi_linestate_i(utmi_linestate),
 .cfg_awready_o(s_axi_awready),
 .cfg_wready_o(s_axi_wready),
 .cfg_bvalid_o(s_axi_bvalid),
 .cfg_bresp_o(s_axi_bresp),
 .cfg_arready_o(s_axi_arready),
 .cfg_rvalid_o(s_axi_rvalid),
 .cfg_rdata_o(s_axi_rdata),
 .cfg_rresp_o(s_axi_rresp),
 .intr_o(),
 .utmi_data_out_o(utmi_data_out),
 .utmi_txvalid_o(utmi_txvalid),
 .utmi_op_mode_o(utmi_op_mode),
 .utmi_xcvrselect_o(utmi_xcvrselect),
 .utmi_termselect_o(utmi_termselect),
 .utmi_dppulldown_o(utmi_dppulldown),
 .utmi_dmpulldown_o(utmi_dmpulldown)
);
ulpi_wrapper  u_ulpi_wrapper(
 .test_go(test_go), .test_req(test_req), .test_reply(test_reply), .chirp(own), .chirp_data(chirp_data), .chirp_stp(chirp_stp),
 .ulpi_clk60_i(clk),
 .ulpi_rst_i(!resetn),
 .ulpi_data_out_i(ulpi_data),
 .ulpi_dir_i(ulpi_dir),
 .ulpi_nxt_i(ulpi_nxt),
 .utmi_data_out_i(utmi_data_out),
 .utmi_txvalid_i(utmi_txvalid),
 .utmi_op_mode_i(normal ? 2'b00 : utmi_op_mode),
 .utmi_xcvrselect_i(utmi_xcvrselect),
 .utmi_termselect_i(utmi_termselect),
 .utmi_dppulldown_i(utmi_dppulldown),
 .utmi_dmpulldown_i(utmi_dmpulldown),
 .ulpi_data_in_o(drive),
 .ulpi_stp_o(link_stp),
 .utmi_data_in_o(utmi_data_in),
 .utmi_txready_o(utmi_txready),
 .utmi_rxvalid_o(utmi_rxvalid),
 .utmi_rxactive_o(utmi_rxactive),
 .utmi_rxerror_o(utmi_rxerror),
 .utmi_linestate_o(utmi_linestate)
);

// One registered sample per PHY clock. Timestamp wraps every 17.48 ms.
reg [19:0] phy_count;
always @(posedge clk) if(!resetn) phy_count<=0; else phy_count<=phy_count+1;
(* mark_debug = "true", keep = "true" *) reg [51:0] ulpi_trace;
always @(posedge clk)
 ulpi_trace <= {phy_count, resetn, own, diag[2:0], utmi_linestate,
                utmi_termselect, utmi_xcvrselect, utmi_op_mode,
                utmi_dppulldown, link_stp, ulpi_nxt, ulpi_dir,
                test_reply[7:0], ulpi_data};
endmodule
