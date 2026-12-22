// 检查操作数相关性和资源占用，选择可发射的微操作及源数据。
// 原始实现  hdl/verilog/rvv/design/rvv_backend_dispatch.sv
// 直接子实例  7 个，按下方实例名查找
// CoralNPU M4 | rvv_backend_dispatch | SV → Verilog
module rvv_backend_dispatch (
	clk_i,
	rst_n_i,
	uop_valid_uop2dp_i,
	uop_uop2dp_i,
	uop_ready_dp2uop_o,
	rs_valid_dp2alu_o,
	rs_dp2alu_o,
	rs_ready_alu2dp_i,
	rs_valid_dp2pmtrdt_o,
	rs_dp2pmtrdt_o,
	rs_ready_pmtrdt2dp_i,
	rs_valid_dp2mul_o,
	rs_dp2mul_o,
	rs_ready_mul2dp_i,
	rs_valid_dp2div_o,
	rs_dp2div_o,
	rs_ready_div2dp_i,
	rs_valid_dp2falu_o,
	rs_dp2falu_o,
	rs_ready_falu2dp_i,
	rs_valid_dp2zvt_o,
	rs_dp2zvt_o,
	rs_ready_zvt2dp_i,
	rs_valid_dp2lsu_o,
	rs_dp2lsu_o,
	rs_ready_lsu2dp_i,
	mapinfo_valid_dp2lsu_o,
	mapinfo_dp2lsu_o,
	mapinfo_ready_lsu2dp_i,
	uop_valid_dp2rob_o,
	uop_dp2rob_o,
	uop_ready_rob2dp_i,
	rob_entry_rob2dp_i,
	rd_index_dp2vrf_o,
	rd_data_vrf2dp_i,
	v0_mask_vrf2dp_i,
	rob_entry_i
);
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input wire [2:0] uop_valid_uop2dp_i;  // 输入 uop 有效 uop dp
	input wire [602:0] uop_uop2dp_i;  // 输入 uop uop dp
	output wire [2:0] uop_ready_dp2uop_o;  // 输出 uop 就绪 dp uop
	output wire [2:0] rs_valid_dp2alu_o;  // 输出 rs 有效 dp 算术逻辑单元
	output wire [1790:0] rs_dp2alu_o;  // 输出 rs dp 算术逻辑单元
	input wire [2:0] rs_ready_alu2dp_i;  // 输入 rs 就绪 算术逻辑单元 dp
	output wire [2:0] rs_valid_dp2pmtrdt_o;  // 输出 rs 有效 dp
	output wire [1628:0] rs_dp2pmtrdt_o;  // 输出 rs dp
	input wire [2:0] rs_ready_pmtrdt2dp_i;  // 输入 rs 就绪 dp
	output wire [2:0] rs_valid_dp2mul_o;  // 输出 rs 有效 dp 乘法
	output wire [1316:0] rs_dp2mul_o;  // 输出 rs dp 乘法
	input wire [2:0] rs_ready_mul2dp_i;  // 输入 rs 就绪 乘法 dp
	output wire [2:0] rs_valid_dp2div_o;  // 输出 rs 有效 dp 除法
	output wire [947:0] rs_dp2div_o;  // 输出 rs dp 除法
	input wire [2:0] rs_ready_div2dp_i;  // 输入 rs 就绪 除法 dp
	output wire [2:0] rs_valid_dp2falu_o;  // 输出 rs 有效 dp falu
	output wire [1601:0] rs_dp2falu_o;  // 输出 rs dp falu
	input wire [2:0] rs_ready_falu2dp_i;  // 输入 rs 就绪 falu dp
	output wire [2:0] rs_valid_dp2zvt_o;  // 输出 rs 有效 dp zvt
	output wire [1115:0] rs_dp2zvt_o;  // 输出 rs dp zvt
	input wire [2:0] rs_ready_zvt2dp_i;  // 输入 rs 就绪 zvt dp
	output wire [2:0] rs_valid_dp2lsu_o;  // 输出 rs 有效 dp 访存单元
	output wire [950:0] rs_dp2lsu_o;  // 输出 rs dp 访存单元
	input wire [2:0] rs_ready_lsu2dp_i;  // 输入 rs 就绪 访存单元 dp
	output wire [2:0] mapinfo_valid_dp2lsu_o;  // 输出 有效 dp 访存单元
	output wire [128:0] mapinfo_dp2lsu_o;  // 输出 dp 访存单元
	input wire [2:0] mapinfo_ready_lsu2dp_i;  // 输入 就绪 访存单元 dp
	output wire [2:0] uop_valid_dp2rob_o;  // 输出 uop 有效 dp rob
	output wire [392:0] uop_dp2rob_o;  // 输出 uop dp rob
	input wire [2:0] uop_ready_rob2dp_i;  // 输入 uop 就绪 rob dp
	input wire [3:0] rob_entry_rob2dp_i;  // 输入 rob 表项 rob dp
	output wire [29:0] rd_index_dp2vrf_o;  // 输出 读 索引 dp vrf
	input wire [767:0] rd_data_vrf2dp_i;  // 输入 读 数据 vrf dp
	input wire [127:0] v0_mask_vrf2dp_i;  // 输入 v 掩码 vrf dp
	input wire [4063:0] rob_entry_i;  // 输入 rob 表项
	wire [56:0] suc_uop;
	wire [143:0] pre_uop_rob;
	wire [17:0] pre_uop_uop;
	wire [203:0] raw_uop_rob;
	wire [11:4] raw_uop_uop;
	wire [77:0] strct_uop;
	wire [0:0] arch_hazard;
	wire [1535:0] uop_operand;
	wire [1535:0] vrf_byp;
	wire [2591:0] rob_byp;
	wire [20:0] uop_ctrl;
	wire [104:0] uop_info;
	wire [239:0] uop_operand_byte_type;
	wire [8:0] lmul;
	wire [23:0] vlmax;
	wire [8:0] vlmax_shift;
	wire [11:0] rob_address;
	genvar _gv_i_40;
	function automatic [2:0] sv2v_cast_3;
		input reg [2:0] inp;  // 输入 inp
		sv2v_cast_3 = inp;
	endfunction
	generate
		for (_gv_i_40 = 0; _gv_i_40 < 3; _gv_i_40 = _gv_i_40 + 1) begin : gen_vlmax
			localparam i = _gv_i_40;
			assign lmul[i * 3+:3] = (uop_uop2dp_i[(i * 201) + 154-:5] == 5'd3 ? uop_uop2dp_i[(i * 201) + 115-:3] : uop_uop2dp_i[(i * 201) + 118-:3]);
			assign vlmax_shift[i * 3+:3] = ((sv2v_cast_3(lmul[(i * 3) + 1-:2]) + 4) - sv2v_cast_3(uop_uop2dp_i[(i * 201) + 121-:3])) - {lmul[(i * 3) + 2], 2'b00};
			assign vlmax[i * 8+:8] = 8'sd1 << vlmax_shift[i * 3+:3];
		end
		for (_gv_i_40 = 0; _gv_i_40 < 3; _gv_i_40 = _gv_i_40 + 1) begin : gen_suc_uop
			localparam i = _gv_i_40;
			assign suc_uop[(i * 19) + 18-:5] = uop_uop2dp_i[(i * 201) + 62-:5];
			assign suc_uop[(i * 19) + 13] = uop_uop2dp_i[(i * 201) + 54];
			assign suc_uop[(i * 19) + 12-:5] = uop_uop2dp_i[(i * 201) + 53-:5];
			assign suc_uop[(i * 19) + 7] = uop_uop2dp_i[(i * 201) + 45];
			assign suc_uop[(i * 19) + 6-:5] = uop_uop2dp_i[(i * 201) + 78-:5];
			assign suc_uop[(i * 19) + 1] = uop_uop2dp_i[(i * 201) + 69];
			assign suc_uop[i * 19] = uop_uop2dp_i[(i * 201) + 80];
		end
		for (_gv_i_40 = 0; _gv_i_40 < 16; _gv_i_40 = _gv_i_40 + 1) begin : gen_pre_uop_rob
			localparam i = _gv_i_40;
			assign pre_uop_rob[(i * 9) + 8-:5] = rob_entry_i[(i * 254) + 219-:5];
			assign pre_uop_rob[(i * 9) + 3-:2] = rob_entry_i[(i * 254) + 214-:2];
			assign pre_uop_rob[(i * 9) + 1] = rob_entry_i[(i * 254) + 220];
			assign pre_uop_rob[i * 9] = rob_entry_i[(i * 254) + 221];
		end
		for (_gv_i_40 = 0; _gv_i_40 < 3; _gv_i_40 = _gv_i_40 + 1) begin : gen_raw_uop_rob
			localparam i = _gv_i_40;
			rvv_backend_dispatch_raw_uop_rob u_raw_uop_rob(
				.raw_uop_rob_o(raw_uop_rob[i * 68+:68]),
				.suc_uop_i(suc_uop[i * 19+:19]),
				.pre_uop_i(pre_uop_rob)
			);
		end
		for (_gv_i_40 = 0; _gv_i_40 < 2; _gv_i_40 = _gv_i_40 + 1) begin : gen_pre_uop_uop
			localparam i = _gv_i_40;
			assign pre_uop_uop[(i * 9) + 8-:5] = uop_uop2dp_i[(i * 201) + 78-:5];
			assign pre_uop_uop[(i * 9) + 1] = 1'b0;
			assign pre_uop_uop[(i * 9) + 3-:2] = (uop_uop2dp_i[(i * 201) + 70] ? 2'd1 : 2'd2);
			assign pre_uop_uop[i * 9] = uop_uop2dp_i[(i * 201) + 70] & uop_valid_uop2dp_i[i];
		end
		for (_gv_i_40 = 1; _gv_i_40 < 3; _gv_i_40 = _gv_i_40 + 1) begin : gen_raw_uop_uop
			localparam i = _gv_i_40;
			rvv_backend_dispatch_raw_uop_uop #(.PREUOP_NUM(i)) u_raw_uop_uop(
				.raw_uop_uop_o(raw_uop_uop[i * 4+:4]),
				.suc_uop_i(suc_uop[i * 19+:19]),
				.pre_uop_i(pre_uop_uop[9 * ((i - 1) - (i - 1))+:9 * i])
			);
		end
		for (_gv_i_40 = 0; _gv_i_40 < 3; _gv_i_40 = _gv_i_40 + 1) begin : gen_strct_uop
			localparam i = _gv_i_40;
			assign strct_uop[(i * 26) + 25-:5] = uop_uop2dp_i[(i * 201) + 62-:5];
			assign strct_uop[(i * 26) + 20] = uop_uop2dp_i[(i * 201) + 54];
			assign strct_uop[(i * 26) + 19-:5] = uop_uop2dp_i[(i * 201) + 53-:5];
			assign strct_uop[(i * 26) + 14] = uop_uop2dp_i[(i * 201) + 45];
			assign strct_uop[(i * 26) + 13-:5] = uop_uop2dp_i[(i * 201) + 78-:5];
			assign strct_uop[(i * 26) + 8] = uop_uop2dp_i[(i * 201) + 69];
			assign strct_uop[(i * 26) + 7-:5] = uop_uop2dp_i[(i * 201) + 154-:5];
			assign strct_uop[(i * 26) + 2-:3] = uop_uop2dp_i[(i * 201) + 149-:3];
		end
	endgenerate
	rvv_backend_dispatch_structure_hazard u_structure_hazard(
		.rd_index_o(rd_index_dp2vrf_o),
		.arch_hazard_o(arch_hazard),
		.strct_uop_i(strct_uop)
	);
	generate
		for (_gv_i_40 = 0; _gv_i_40 < 16; _gv_i_40 = _gv_i_40 + 1) begin : gen_rob_byp
			localparam i = _gv_i_40;
			assign rob_byp[(i * 162) + 161-:128] = rob_entry_i[(i * 254) + 212-:128];
			assign rob_byp[(i * 162) + 33-:32] = rob_entry_i[(i * 254) + 84-:32];
			assign rob_byp[(i * 162) + 1] = 1'b0;
			assign rob_byp[i * 162] = 1'b0;
		end
	endgenerate
	rvv_backend_dispatch_operand u_operand(
		.vrf_byp_o(vrf_byp),
		.uop_uop2dp_i(uop_uop2dp_i),
		.rd_data_vrf2dp_i(rd_data_vrf2dp_i),
		.v0_mask_vrf2dp_i(v0_mask_vrf2dp_i)
	);
	generate
		for (_gv_i_40 = 0; _gv_i_40 < 3; _gv_i_40 = _gv_i_40 + 1) begin : gen_bypass_data
			localparam i = _gv_i_40;
			rvv_backend_dispatch_bypass u_bypass(
				.uop_operand_o(uop_operand[i * 512+:512]),
				.rob_byp_i(rob_byp),
				.vrf_byp_i(vrf_byp[i * 512+:512]),
				.raw_uop_rob_i(raw_uop_rob[i * 68+:68])
			);
		end
		for (_gv_i_40 = 0; _gv_i_40 < 3; _gv_i_40 = _gv_i_40 + 1) begin : gen_uop_ctrl
			localparam i = _gv_i_40;
			assign uop_ctrl[(i * 7) + 6-:5] = uop_uop2dp_i[(i * 201) + 154-:5];
			assign uop_ctrl[(i * 7) + 1] = uop_uop2dp_i[(i * 201) + 1];
			assign uop_ctrl[i * 7] = uop_uop2dp_i[i * 201];
		end
	endgenerate
	rvv_backend_dispatch_ctrl u_ctrl(
		.raw_uop_rob_i(raw_uop_rob),
		.raw_uop_uop_i(raw_uop_uop),
		.arch_hazard_i(arch_hazard),
		.uop_ctrl_i(uop_ctrl),
		.uop_valid_uop2dp_i(uop_valid_uop2dp_i),
		.uop_ready_dp2uop_o(uop_ready_dp2uop_o),
		.rs_valid_dp2alu_o(rs_valid_dp2alu_o),
		.rs_ready_alu2dp_i(rs_ready_alu2dp_i),
		.rs_valid_dp2pmtrdt_o(rs_valid_dp2pmtrdt_o),
		.rs_ready_pmtrdt2dp_i(rs_ready_pmtrdt2dp_i),
		.rs_valid_dp2mul_o(rs_valid_dp2mul_o),
		.rs_ready_mul2dp_i(rs_ready_mul2dp_i),
		.rs_valid_dp2div_o(rs_valid_dp2div_o),
		.rs_ready_div2dp_i(rs_ready_div2dp_i),
		.rs_valid_dp2falu_o(rs_valid_dp2falu_o),
		.rs_ready_falu2dp_i(rs_ready_falu2dp_i),
		.rs_valid_dp2zvt_o(rs_valid_dp2zvt_o),
		.rs_ready_zvt2dp_i(rs_ready_zvt2dp_i),
		.rs_valid_dp2lsu_o(rs_valid_dp2lsu_o),
		.rs_ready_lsu2dp_i(rs_ready_lsu2dp_i),
		.mapinfo_valid_dp2lsu_o(mapinfo_valid_dp2lsu_o),
		.mapinfo_ready_lsu2dp_i(mapinfo_ready_lsu2dp_i),
		.uop_valid_dp2rob_o(uop_valid_dp2rob_o),
		.uop_ready_rob2dp_i(uop_ready_rob2dp_i)
	);
	generate
		for (_gv_i_40 = 0; _gv_i_40 < 3; _gv_i_40 = _gv_i_40 + 1) begin : gen_opr_bype_type
			localparam i = _gv_i_40;
			assign uop_info[(i * 35) + 34-:3] = ((uop_uop2dp_i[(i * 201) + 154-:5] == 5'd7) & (uop_uop2dp_i[(i * 201) + 155] == 1'd0) ? uop_uop2dp_i[(i * 201) + 4-:3] : uop_uop2dp_i[(i * 201) + 9-:3]);
			assign uop_info[(i * 35) + 31-:5] = uop_uop2dp_i[(i * 201) + 154-:5];
			assign uop_info[(i * 35) + 26-:3] = uop_uop2dp_i[(i * 201) + 73-:3];
			assign uop_info[(i * 35) + 23-:3] = uop_uop2dp_i[(i * 201) + 57-:3];
			assign uop_info[(i * 35) + 20-:3] = uop_uop2dp_i[(i * 201) + 48-:3];
			assign uop_info[(i * 35) + 17-:7] = uop_uop2dp_i[(i * 201) + 136-:7];
			assign uop_info[(i * 35) + 10-:8] = uop_uop2dp_i[(i * 201) + 92-:8];
			assign uop_info[(i * 35) + 2] = uop_uop2dp_i[(i * 201) + 80];
			assign uop_info[(i * 35) + 1] = uop_uop2dp_i[(i * 201) + 84];
			assign uop_info[i * 35] = uop_uop2dp_i[(i * 201) + 83];
			rvv_backend_dispatch_opr_byte_type u_opr_byte_type(
				.operand_byte_type_o(uop_operand_byte_type[i * 80+:80]),
				.uop_info_i(uop_info[i * 35+:35]),
				.v0_data_i(uop_operand[(i * 512) + 127-:128])
			);
		end
	endgenerate
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;  // 输入 inp
		sv2v_cast_4 = inp;
	endfunction
	function automatic [127:0] sv2v_cast_128;
		input reg [127:0] inp;  // 输入 inp
		sv2v_cast_128 = inp;
	endfunction
	generate
		for (_gv_i_40 = 0; _gv_i_40 < 3; _gv_i_40 = _gv_i_40 + 1) begin : gen_output_sig
			localparam i = _gv_i_40;
			if (i == 0) begin : gen_rob_address_0
				assign rob_address[0+:4] = rob_entry_rob2dp_i;
			end
			else begin : gen_rob_address_i
				assign rob_address[i * 4+:4] = rob_address[(i - 1) * 4+:4] + sv2v_cast_4(uop_uop2dp_i[((i - 1) * 201) + 1]);
			end
			assign rs_dp2alu_o[(i * 597) + 596-:32] = uop_uop2dp_i[(i * 201) + 200-:32];
			assign rs_dp2alu_o[(i * 597) + 564-:4] = rob_address[i * 4+:4];
			assign rs_dp2alu_o[(i * 597) + 560-:6] = uop_uop2dp_i[(i * 201) + 160-:6];
			assign rs_dp2alu_o[(i * 597) + 554-:3] = uop_uop2dp_i[(i * 201) + 163-:3];
			assign rs_dp2alu_o[(i * 597) + 551] = uop_uop2dp_i[(i * 201) + 154-:5] == 5'd5;
			assign rs_dp2alu_o[(i * 597) + 550-:7] = uop_uop2dp_i[(i * 201) + 136-:7];
			assign rs_dp2alu_o[(i * 597) + 543-:8] = uop_uop2dp_i[(i * 201) + 92-:8];
			assign rs_dp2alu_o[(i * 597) + 535] = uop_uop2dp_i[(i * 201) + 80];
			assign rs_dp2alu_o[(i * 597) + 534-:2] = uop_uop2dp_i[(i * 201) + 127-:2];
			assign rs_dp2alu_o[(i * 597) + 532-:128] = uop_operand[(i * 512) + 127-:128];
			assign rs_dp2alu_o[(i * 597) + 404] = uop_uop2dp_i[(i * 201) + 79];
			assign rs_dp2alu_o[(i * 597) + 403-:128] = uop_operand[(i * 512) + 255-:128];
			assign rs_dp2alu_o[(i * 597) + 275] = uop_uop2dp_i[(i * 201) + 69];
			assign rs_dp2alu_o[(i * 597) + 274-:3] = uop_uop2dp_i[(i * 201) + 73-:3];
			assign rs_dp2alu_o[(i * 597) + 271-:5] = uop_uop2dp_i[(i * 201) + 62-:5];
			assign rs_dp2alu_o[(i * 597) + 266-:128] = (uop_uop2dp_i[(i * 201) + 54] ? uop_operand[(i * 512) + 511-:128] : sv2v_cast_128(uop_uop2dp_i[(i * 201) + 44-:32]));
			assign rs_dp2alu_o[(i * 597) + 138] = uop_uop2dp_i[(i * 201) + 54];
			assign rs_dp2alu_o[(i * 597) + 137] = uop_uop2dp_i[(i * 201) + 12];
			assign rs_dp2alu_o[(i * 597) + 136-:128] = uop_operand[(i * 512) + 383-:128];
			assign rs_dp2alu_o[(i * 597) + 8] = uop_uop2dp_i[(i * 201) + 45];
			assign rs_dp2alu_o[(i * 597) + 7-:3] = uop_uop2dp_i[(i * 201) + 48-:3];
			assign rs_dp2alu_o[(i * 597) + 4] = uop_uop2dp_i[(i * 201) + 6];
			assign rs_dp2alu_o[(i * 597) + 3] = uop_uop2dp_i[(i * 201) + 5];
			assign rs_dp2alu_o[(i * 597) + 2-:3] = uop_uop2dp_i[(i * 201) + 9-:3];
			assign rs_dp2pmtrdt_o[(i * 543) + 542-:32] = uop_uop2dp_i[(i * 201) + 200-:32];
			assign rs_dp2pmtrdt_o[(i * 543) + 510-:4] = rob_address[i * 4+:4];
			assign rs_dp2pmtrdt_o[(i * 543) + 506-:5] = uop_uop2dp_i[(i * 201) + 154-:5];
			assign rs_dp2pmtrdt_o[(i * 543) + 501-:6] = uop_uop2dp_i[(i * 201) + 160-:6];
			assign rs_dp2pmtrdt_o[(i * 543) + 495-:3] = uop_uop2dp_i[(i * 201) + 163-:3];
			assign rs_dp2pmtrdt_o[(i * 543) + 492-:8] = uop_uop2dp_i[(i * 201) + 92-:8];
			assign rs_dp2pmtrdt_o[(i * 543) + 484] = uop_uop2dp_i[(i * 201) + 80];
			assign rs_dp2pmtrdt_o[(i * 543) + 483-:8] = vlmax[i * 8+:8];
			assign rs_dp2pmtrdt_o[(i * 543) + 475-:128] = uop_operand[(i * 512) + 127-:128];
			assign rs_dp2pmtrdt_o[(i * 543) + 344-:128] = uop_operand[(i * 512) + 511-:128];
			assign rs_dp2pmtrdt_o[(i * 543) + 347-:3] = uop_uop2dp_i[(i * 201) + 57-:3];
			assign rs_dp2pmtrdt_o[(i * 543) + 216] = uop_uop2dp_i[(i * 201) + 54];
			assign rs_dp2pmtrdt_o[(i * 543) + 52-:5] = uop_uop2dp_i[(i * 201) + 53-:5];
			assign rs_dp2pmtrdt_o[(i * 543) + 212-:128] = uop_operand[(i * 512) + 383-:128];
			assign rs_dp2pmtrdt_o[(i * 543) + 215-:3] = uop_uop2dp_i[(i * 201) + 48-:3];
			assign rs_dp2pmtrdt_o[(i * 543) + 84-:32] = uop_operand_byte_type[(i * 80) + 79-:32];
			assign rs_dp2pmtrdt_o[(i * 543) + 47-:3] = uop_uop2dp_i[(i * 201) + 73-:3];
			assign rs_dp2pmtrdt_o[(i * 543) + 44-:5] = uop_uop2dp_i[(i * 201) + 78-:5];
			assign rs_dp2pmtrdt_o[(i * 543) + 39-:32] = uop_uop2dp_i[(i * 201) + 44-:32];
			assign rs_dp2pmtrdt_o[(i * 543) + 7] = uop_uop2dp_i[(i * 201) + 6];
			assign rs_dp2pmtrdt_o[(i * 543) + 6] = uop_uop2dp_i[(i * 201) + 5];
			assign rs_dp2pmtrdt_o[(i * 543) + 5-:3] = uop_uop2dp_i[(i * 201) + 9-:3];
			assign rs_dp2pmtrdt_o[(i * 543) + 2-:3] = uop_uop2dp_i[(i * 201) + 124-:3];
			assign rs_dp2mul_o[(i * 439) + 438-:32] = uop_uop2dp_i[(i * 201) + 200-:32];
			assign rs_dp2mul_o[(i * 439) + 406-:4] = rob_address[i * 4+:4];
			assign rs_dp2mul_o[(i * 439) + 402-:6] = uop_uop2dp_i[(i * 201) + 160-:6];
			assign rs_dp2mul_o[(i * 439) + 396-:3] = uop_uop2dp_i[(i * 201) + 163-:3];
			assign rs_dp2mul_o[(i * 439) + 393-:2] = uop_uop2dp_i[(i * 201) + 127-:2];
			assign rs_dp2mul_o[(i * 439) + 391-:128] = (uop_uop2dp_i[(i * 201) + 54] ? uop_operand[(i * 512) + 511-:128] : sv2v_cast_128(uop_uop2dp_i[(i * 201) + 44-:32]));
			assign rs_dp2mul_o[(i * 439) + 263] = uop_uop2dp_i[(i * 201) + 54];
			assign rs_dp2mul_o[(i * 439) + 262] = uop_uop2dp_i[(i * 201) + 12];
			assign rs_dp2mul_o[(i * 439) + 261-:128] = uop_operand[(i * 512) + 383-:128];
			assign rs_dp2mul_o[(i * 439) + 133] = uop_uop2dp_i[(i * 201) + 45];
			assign rs_dp2mul_o[(i * 439) + 132-:3] = uop_uop2dp_i[(i * 201) + 48-:3];
			assign rs_dp2mul_o[(i * 439) + 129-:128] = uop_operand[(i * 512) + 255-:128];
			assign rs_dp2mul_o[(i * 439) + 1] = uop_uop2dp_i[(i * 201) + 69];
			assign rs_dp2mul_o[i * 439] = uop_uop2dp_i[(i * 201) + 7];
			assign rs_dp2div_o[(i * 316) + 315-:32] = uop_uop2dp_i[(i * 201) + 200-:32];
			assign rs_dp2div_o[(i * 316) + 283-:4] = rob_address[i * 4+:4];
			assign rs_dp2div_o[(i * 316) + 279-:6] = uop_uop2dp_i[(i * 201) + 160-:6];
			assign rs_dp2div_o[(i * 316) + 273-:3] = uop_uop2dp_i[(i * 201) + 163-:3];
			assign rs_dp2div_o[(i * 316) + 270] = uop_uop2dp_i[(i * 201) + 154-:5] == 5'd6;
			assign rs_dp2div_o[(i * 316) + 269-:128] = (uop_uop2dp_i[(i * 201) + 54] ? uop_operand[(i * 512) + 511-:128] : sv2v_cast_128(uop_uop2dp_i[(i * 201) + 44-:32]));
			assign rs_dp2div_o[(i * 316) + 141] = uop_uop2dp_i[(i * 201) + 54];
			assign rs_dp2div_o[(i * 316) + 140] = uop_uop2dp_i[(i * 201) + 12];
			assign rs_dp2div_o[(i * 316) + 139-:128] = uop_operand[(i * 512) + 383-:128];
			assign rs_dp2div_o[(i * 316) + 10-:3] = uop_uop2dp_i[(i * 201) + 48-:3];
			assign rs_dp2div_o[(i * 316) + 11] = uop_uop2dp_i[(i * 201) + 45];
			assign rs_dp2div_o[(i * 316) + 7-:3] = uop_uop2dp_i[(i * 201) + 124-:3];
			assign rs_dp2div_o[(i * 316) + 4-:5] = uop_uop2dp_i[(i * 201) + 62-:5];
			assign rs_dp2falu_o[(i * 534) + 533-:32] = uop_uop2dp_i[(i * 201) + 200-:32];
			assign rs_dp2falu_o[(i * 534) + 501-:4] = rob_address[i * 4+:4];
			assign rs_dp2falu_o[(i * 534) + 497-:6] = uop_uop2dp_i[(i * 201) + 160-:6];
			assign rs_dp2falu_o[(i * 534) + 491-:3] = uop_uop2dp_i[(i * 201) + 163-:3];
			assign rs_dp2falu_o[(i * 534) + 488-:5] = uop_uop2dp_i[(i * 201) + 154-:5];
			assign rs_dp2falu_o[(i * 534) + 483-:7] = uop_uop2dp_i[(i * 201) + 136-:7];
			assign rs_dp2falu_o[(i * 534) + 476-:8] = uop_uop2dp_i[(i * 201) + 92-:8];
			assign rs_dp2falu_o[(i * 534) + 468] = uop_uop2dp_i[(i * 201) + 80];
			assign rs_dp2falu_o[(i * 534) + 467-:3] = uop_uop2dp_i[(i * 201) + 124-:3];
			assign rs_dp2falu_o[(i * 534) + 464-:32] = uop_operand[(i * 512) + 31-:32];
			assign rs_dp2falu_o[(i * 534) + 432] = uop_uop2dp_i[(i * 201) + 79];
			assign rs_dp2falu_o[(i * 534) + 431-:5] = uop_uop2dp_i[(i * 201) + 62-:5];
			assign rs_dp2falu_o[(i * 534) + 426-:128] = uop_operand[(i * 512) + 511-:128];
			assign rs_dp2falu_o[(i * 534) + 298] = uop_uop2dp_i[(i * 201) + 54];
			assign rs_dp2falu_o[(i * 534) + 297-:128] = uop_operand[(i * 512) + 383-:128];
			assign rs_dp2falu_o[(i * 534) + 169] = uop_uop2dp_i[(i * 201) + 45];
			assign rs_dp2falu_o[(i * 534) + 168-:3] = uop_uop2dp_i[(i * 201) + 48-:3];
			assign rs_dp2falu_o[(i * 534) + 165-:128] = uop_operand[(i * 512) + 255-:128];
			assign rs_dp2falu_o[(i * 534) + 37] = uop_uop2dp_i[(i * 201) + 69];
			assign rs_dp2falu_o[(i * 534) + 36-:32] = uop_uop2dp_i[(i * 201) + 44-:32];
			assign rs_dp2falu_o[(i * 534) + 4] = uop_uop2dp_i[(i * 201) + 12];
			assign rs_dp2falu_o[(i * 534) + 3] = uop_uop2dp_i[(i * 201) + 5];
			assign rs_dp2falu_o[(i * 534) + 2-:3] = uop_uop2dp_i[(i * 201) + 9-:3];
			assign rs_dp2zvt_o[(i * 372) + 371-:32] = uop_uop2dp_i[(i * 201) + 200-:32];
			assign rs_dp2zvt_o[(i * 372) + 339-:4] = uop_uop2dp_i[(i * 201) + 167-:4];
			assign rs_dp2zvt_o[(i * 372) + 335-:4] = rob_address[i * 4+:4];
			assign rs_dp2zvt_o[(i * 372) + 331-:6] = uop_uop2dp_i[(i * 201) + 160-:6];
			assign rs_dp2zvt_o[(i * 372) + 325-:3] = uop_uop2dp_i[(i * 201) + 163-:3];
			assign rs_dp2zvt_o[(i * 372) + 322-:5] = uop_uop2dp_i[(i * 201) + 53-:5];
			assign rs_dp2zvt_o[(i * 372) + 317] = uop_uop2dp_i[(i * 201) + 154-:5] == 5'd16;
			assign rs_dp2zvt_o[(i * 372) + 316] = uop_uop2dp_i[(i * 201) + 146];
			assign rs_dp2zvt_o[(i * 372) + 315-:7] = uop_uop2dp_i[(i * 201) + 136-:7];
			assign rs_dp2zvt_o[(i * 372) + 308] = uop_uop2dp_i[(i * 201) + 112];
			assign rs_dp2zvt_o[(i * 372) + 307-:2] = uop_uop2dp_i[(i * 201) + 111-:2];
			assign rs_dp2zvt_o[(i * 372) + 305-:14] = uop_uop2dp_i[(i * 201) + 109-:14];
			assign rs_dp2zvt_o[(i * 372) + 291-:5] = uop_uop2dp_i[(i * 201) + 89-:5];
			assign rs_dp2zvt_o[(i * 372) + 286-:3] = uop_uop2dp_i[(i * 201) + 95-:3];
			assign rs_dp2zvt_o[(i * 372) + 283-:3] = uop_uop2dp_i[(i * 201) + 121-:3];
			assign rs_dp2zvt_o[(i * 372) + 280-:3] = uop_uop2dp_i[(i * 201) + 65-:3];
			assign rs_dp2zvt_o[(i * 372) + 277-:3] = sv2v_cast_3(uop_uop2dp_i[(i * 201) + 124-:3]);
			assign rs_dp2zvt_o[(i * 372) + 274-:9] = {uop_uop2dp_i[(i * 201) + 43-:4], uop_uop2dp_i[(i * 201) + 37], uop_uop2dp_i[(i * 201) + 16-:4]};
			assign rs_dp2zvt_o[(i * 372) + 265-:128] = uop_operand[(i * 512) + 511-:128];
			assign rs_dp2zvt_o[(i * 372) + 137-:128] = uop_operand[(i * 512) + 383-:128];
			assign rs_dp2zvt_o[(i * 372) + 9-:5] = uop_uop2dp_i[(i * 201) + 78-:5];
			assign rs_dp2zvt_o[(i * 372) + 4] = uop_uop2dp_i[(i * 201) + 6];
			assign rs_dp2zvt_o[(i * 372) + 3] = uop_uop2dp_i[(i * 201) + 5];
			assign rs_dp2zvt_o[(i * 372) + 2-:3] = uop_uop2dp_i[(i * 201) + 9-:3];
			assign rs_dp2lsu_o[(i * 317) + 316-:32] = uop_uop2dp_i[(i * 201) + 200-:32];
			assign rs_dp2lsu_o[(i * 317) + 284] = uop_uop2dp_i[(i * 201) + 45];
			assign rs_dp2lsu_o[(i * 317) + 283-:5] = uop_uop2dp_i[(i * 201) + 53-:5];
			assign rs_dp2lsu_o[(i * 317) + 278-:128] = uop_operand[(i * 512) + 383-:128];
			assign rs_dp2lsu_o[(i * 317) + 150] = uop_uop2dp_i[(i * 201) + 69];
			assign rs_dp2lsu_o[(i * 317) + 149-:5] = uop_uop2dp_i[(i * 201) + 78-:5];
			assign rs_dp2lsu_o[(i * 317) + 144-:128] = uop_operand[(i * 512) + 255-:128];
			assign rs_dp2lsu_o[(i * 317) + 16] = uop_uop2dp_i[(i * 201) + 79];
			assign rs_dp2lsu_o[(i * 317) + 15-:16] = uop_operand_byte_type[(i * 80) + 15-:16];
			assign mapinfo_dp2lsu_o[(i * 43) + 42-:32] = uop_uop2dp_i[(i * 201) + 200-:32];
			assign mapinfo_dp2lsu_o[(i * 43) + 10] = mapinfo_valid_dp2lsu_o[i];
			assign mapinfo_dp2lsu_o[(i * 43) + 9-:4] = rob_address[i * 4+:4];
			assign mapinfo_dp2lsu_o[(i * 43) + 5] = uop_uop2dp_i[(i * 201) + 146];
			assign mapinfo_dp2lsu_o[(i * 43) + 4-:5] = uop_uop2dp_i[(i * 201) + 78-:5];
			assign uop_dp2rob_o[(i * 131) + 130-:32] = uop_uop2dp_i[(i * 201) + 200-:32];
			assign uop_dp2rob_o[(i * 131) + 98-:4] = uop_uop2dp_i[(i * 201) + 167-:4];
			assign uop_dp2rob_o[(i * 131) + 94] = uop_uop2dp_i[(i * 201) + 168];
			assign uop_dp2rob_o[i * 131] = uop_uop2dp_i[(i * 201) + 5];
			assign uop_dp2rob_o[(i * 131) + 93-:5] = uop_uop2dp_i[(i * 201) + 78-:5];
			assign uop_dp2rob_o[(i * 131) + 88-:2] = (uop_uop2dp_i[(i * 201) + 70] ? 2'd1 : (uop_uop2dp_i[(i * 201) + 67] ? 2'd3 : (uop_uop2dp_i[(i * 201) + 68] ? 2'd2 : 2'd0)));
			assign uop_dp2rob_o[(i * 131) + 86-:32] = uop_operand_byte_type[(i * 80) + 47-:32];
			assign uop_dp2rob_o[(i * 131) + 54] = (uop_uop2dp_i[(i * 201) + 154-:5] == 5'd7) & (uop_uop2dp_i[(i * 201) + 157-:2] == 2'd3);
			assign uop_dp2rob_o[(i * 131) + 53-:53] = uop_uop2dp_i[(i * 201) + 145-:53];
		end
	endgenerate
endmodule
