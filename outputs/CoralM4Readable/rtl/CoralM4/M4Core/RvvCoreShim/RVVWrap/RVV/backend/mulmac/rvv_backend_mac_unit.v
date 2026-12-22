// 原始实现  hdl/verilog/rvv/design/rvv_backend_mac_unit.sv
// 直接子实例  15 个，按下方实例名查找
// CoralNPU M4 | rvv_backend_mac_unit | SV → Verilog
module rvv_backend_mac_unit (
	mac2rob_uop_valid_o,
	mac2rob_uop_data_o,
	clk_i,
	rst_n_i,
	rs2mac_uop_valid_i,
	rs2mac_uop_data_i,
	mac_pipe_vld_en_i,
	mac_pipe_data_en_i,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	input clk_i;  // 输入 时钟
	input rst_n_i;  // 输入 复位 n
	input rs2mac_uop_valid_i;  // 输入 rs mac uop 有效
	input wire [438:0] rs2mac_uop_data_i;  // 输入 rs mac uop 数据
	input mac_pipe_vld_en_i;  // 输入 mac pipe vld 使能
	input mac_pipe_data_en_i;  // 输入 mac pipe 数据 使能
	input trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	output wire mac2rob_uop_valid_o;  // 输出 mac rob uop 有效
	output reg [260:0] mac2rob_uop_data_o;  // 输出 mac rob uop 数据
	wire [3:0] mac_uop_rob_entry;
	wire [5:0] mac_uop_funct6;
	wire [2:0] mac_uop_funct3;
	wire [1:0] mac_uop_xrm;
	wire [2:0] mac_top_vs_eew;
	wire [127:0] mac_uop_vs1_data;
	wire [127:0] mac_uop_vs2_data;
	wire [31:0] mac_uop_rs1_data;
	wire [127:0] mac_uop_vs3_data;
	wire mac_uop_index;
	reg is_vv;
	reg [127:0] mac_src2;
	reg [127:0] mac_src1;
	reg [127:0] mac_addsrc;
	reg mac_src2_is_signed;
	reg mac_src1_is_signed;
	reg mac_is_widen;
	reg mac_keep_low_bits;
	reg mac_mul_reverse;
	reg is_vsmul;
	reg is_vmac;
	reg [127:0] mac_src2_mux;
	reg [127:0] mac_src1_mux;
	reg [15:0] mac_src2_is_signed_extend;
	reg [15:0] mac_src1_is_signed_extend;
	reg [127:0] mac8_in0;
	reg [15:0] mac8_in0_is_signed;
	reg [127:0] mac8_in1;
	reg [15:0] mac8_in1_is_signed;
	wire [1023:0] mac8_out;
	reg [63:0] mac8_en;
	wire [1023:0] mac8_out_d1;
	wire [127:0] mac_addsrc_d1;
	wire [255:0] mac_addsrc_widen_d1;
	wire rs2mac_uop_valid_d1;
	wire mac_src2_is_signed_d1;
	wire mac_src1_is_signed_d1;
	wire mac_is_widen_d1;
	wire mac_keep_low_bits_d1;
	wire mac_mul_reverse_d1;
	wire is_vsmul_d1;
	wire is_vmac_d1;
	wire [1:0] mac_uop_xrm_d1;
	wire [2:0] mac_top_vs_eew_d1;
	wire [3:0] mac_uop_rob_entry_d1;
	reg [255:0] mac_rslt_full_eew8_d1;
	reg [255:0] mac_rslt_eew8_widen_d1;
	reg [127:0] mac_rslt_eew8_no_widen_d1;
	reg [15:0] vsmul_round_incr_eew8_d1;
	reg [127:0] vsmul_rslt_eew8_d1;
	reg [15:0] vsmul_sat_eew8_d1;
	reg [127:0] mac_rslt_eew8_d1;
	wire [15:0] update_vxsat_eew8_d1;
	reg [143:0] vmac_mul_add_eew8_no_widen_d1;
	reg [143:0] vmac_mul_sub_eew8_no_widen_d1;
	reg [127:0] vmac_rslt_eew8_no_widen_d1;
	reg [271:0] vmac_mul_add_eew8_widen_d1;
	reg [271:0] vmac_mul_sub_eew8_widen_d1;
	reg [255:0] vmac_rslt_eew8_widen_d1;
	reg [143:0] mac_rslt_part16_eew16_d1;
	reg [255:0] mac_rslt_full_eew16_d1;
	reg [255:0] mac_rslt_eew16_widen_d1;
	reg [127:0] mac_rslt_eew16_no_widen_d1;
	reg [7:0] vsmul_round_incr_eew16_d1;
	reg [127:0] vsmul_rslt_eew16_d1;
	reg [7:0] vsmul_sat_eew16_d1;
	reg [127:0] mac_rslt_eew16_d1;
	reg [15:0] update_vxsat_eew16_d1;
	reg [135:0] vmac_mul_add_eew16_no_widen_d1;
	reg [135:0] vmac_mul_sub_eew16_no_widen_d1;
	reg [127:0] vmac_rslt_eew16_no_widen_d1;
	reg [263:0] vmac_mul_add_eew16_widen_d1;
	reg [263:0] vmac_mul_sub_eew16_widen_d1;
	reg [255:0] vmac_rslt_eew16_widen_d1;
	reg [71:0] mac_rslt_part16_eew32_d1;
	reg [135:0] mac_rslt_part32_eew32_d1;
	reg [199:0] mac_rslt_part48_eew32_d1;
	reg [255:0] mac_rslt_full_eew32_d1;
	reg [255:0] mac_rslt_eew32_widen_d1;
	reg [127:0] mac_rslt_eew32_no_widen_d1;
	reg [3:0] vsmul_round_incr_eew32_d1;
	reg [127:0] vsmul_rslt_eew32_d1;
	reg [3:0] vsmul_sat_eew32_d1;
	reg [127:0] mac_rslt_eew32_d1;
	reg [15:0] update_vxsat_eew32_d1;
	reg [131:0] vmac_mul_add_eew32_no_widen_d1;
	reg [131:0] vmac_mul_sub_eew32_no_widen_d1;
	reg [127:0] vmac_rslt_eew32_no_widen_d1;
	reg [259:0] vmac_mul_add_eew32_widen_d1;
	reg [259:0] vmac_mul_sub_eew32_widen_d1;
	reg [255:0] vmac_rslt_eew32_widen_d1;
	reg [15:0] update_vxsat;
	wire [31:0] mac_uop_pc;
	wire [31:0] mac_uop_pc_d1;
	integer i;
	integer j;
	genvar _gv_z_1;
	genvar _gv_x_1;
	genvar _gv_y_1;
	assign mac_uop_rob_entry = rs2mac_uop_data_i[406-:4];
	assign mac_uop_funct6 = rs2mac_uop_data_i[402-:6];
	assign mac_uop_funct3 = rs2mac_uop_data_i[396-:3];
	assign mac_uop_xrm = rs2mac_uop_data_i[393-:2];
	assign mac_top_vs_eew = rs2mac_uop_data_i[132-:3];
	assign mac_uop_vs1_data = rs2mac_uop_data_i[391-:128];
	assign mac_uop_vs2_data = rs2mac_uop_data_i[261-:128];
	assign mac_uop_vs3_data = rs2mac_uop_data_i[129-:128];
	assign mac_uop_rs1_data = rs2mac_uop_data_i[295:264];
	assign mac_uop_index = rs2mac_uop_data_i[0];
	assign mac_uop_pc = rs2mac_uop_data_i[438-:32];
	localparam OPIVV = 3'b000;
	localparam OPIVX = 3'b100;
	localparam OPMVV = 3'b010;
	localparam OPMVX = 3'b110;
	localparam VMACC = 6'b101101;
	localparam VMADD = 6'b101001;
	localparam VMUL = 6'b100101;
	localparam VMULH = 6'b100111;
	localparam VMULHSU = 6'b100110;
	localparam VMULHU = 6'b100100;
	localparam VNMSAC = 6'b101111;
	localparam VNMSUB = 6'b101011;
	localparam VSMUL_VMVNRR = 6'b100111;
	localparam VWMACC = 6'b111101;
	localparam VWMACCSU = 6'b111111;
	localparam VWMACCU = 6'b111100;
	localparam VWMACCUS = 6'b111110;
	localparam VWMUL = 6'b111011;
	localparam VWMULSU = 6'b111010;
	localparam VWMULU = 6'b111000;
	function automatic [127:0] sv2v_cast_128;
		input reg [127:0] inp;  // 输入 inp
		sv2v_cast_128 = inp;
	endfunction
	always @(*)
		case ({rs2mac_uop_valid_i, mac_uop_funct3})
			{1'b1, OPMVV}: begin
				is_vv = 1'b1;
				case (mac_uop_funct6)
					VMACC: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = mac_uop_vs1_data;
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b1;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VNMSAC: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = mac_uop_vs1_data;
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b1;
						mac_mul_reverse = 1'b1;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VMADD: begin
						mac_src2 = mac_uop_vs3_data;
						mac_src1 = mac_uop_vs1_data;
						mac_addsrc = mac_uop_vs2_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b1;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VNMSUB: begin
						mac_src2 = mac_uop_vs3_data;
						mac_src1 = mac_uop_vs1_data;
						mac_addsrc = mac_uop_vs2_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b1;
						mac_mul_reverse = 1'b1;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VWMACCU: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = sv2v_cast_128(mac_uop_vs1_data[mac_uop_index * 64+:64]);
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b0;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VWMACC: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = sv2v_cast_128(mac_uop_vs1_data[mac_uop_index * 64+:64]);
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VWMACCSU: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = sv2v_cast_128(mac_uop_vs1_data[mac_uop_index * 64+:64]);
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b0;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VMUL: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = mac_uop_vs1_data;
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b1;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VMULH: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = mac_uop_vs1_data;
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VMULHU: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = mac_uop_vs1_data;
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b0;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VMULHSU: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = mac_uop_vs1_data;
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VWMUL: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = sv2v_cast_128(mac_uop_vs1_data[mac_uop_index * 64+:64]);
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VWMULU: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = sv2v_cast_128(mac_uop_vs1_data[mac_uop_index * 64+:64]);
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b0;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VWMULSU: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = sv2v_cast_128(mac_uop_vs1_data[mac_uop_index * 64+:64]);
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					default: begin
						mac_src2 = 'b0;
						mac_src1 = 'b0;
						mac_addsrc = 'b0;
						mac_src2_is_signed = 'b0;
						mac_src1_is_signed = 'b0;
						mac_is_widen = 'b0;
						mac_keep_low_bits = 'b0;
						mac_mul_reverse = 'b0;
						is_vsmul = 'b0;
						is_vmac = 'b0;
					end
				endcase
			end
			{1'b1, OPMVX}: begin
				is_vv = 1'b0;
				case (mac_uop_funct6)
					VMACC: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b1;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VNMSAC: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b1;
						mac_mul_reverse = 1'b1;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VMADD: begin
						mac_src2 = mac_uop_vs3_data;
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = mac_uop_vs2_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b1;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VNMSUB: begin
						mac_src2 = mac_uop_vs3_data;
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = mac_uop_vs2_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b1;
						mac_mul_reverse = 1'b1;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VWMACCU: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b0;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VWMACC: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VWMACCSU: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b0;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VWMACCUS: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = mac_uop_vs3_data;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b1;
					end
					VMUL: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b1;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VMULH: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VMULHU: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b0;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VMULHSU: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VWMUL: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VWMULU: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b0;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					VWMULSU: begin
						mac_src2 = sv2v_cast_128(mac_uop_vs2_data[mac_uop_index * 64+:64]);
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b0;
						mac_is_widen = 1'b1;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b0;
						is_vmac = 1'b0;
					end
					default: begin
						mac_src2 = 'b0;
						mac_src1 = 'b0;
						mac_addsrc = 'b0;
						mac_src2_is_signed = 'b0;
						mac_src1_is_signed = 'b0;
						mac_is_widen = 'b0;
						mac_keep_low_bits = 'b0;
						mac_mul_reverse = 'b0;
						is_vsmul = 'b0;
						is_vmac = 'b0;
					end
				endcase
			end
			{1'b1, OPIVV}: begin
				is_vv = 1'b1;
				case (mac_uop_funct6)
					VSMUL_VMVNRR: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = mac_uop_vs1_data;
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b1;
						is_vmac = 1'b0;
					end
					default: begin
						mac_src2 = 'b0;
						mac_src1 = 'b0;
						mac_addsrc = 'b0;
						mac_src2_is_signed = 'b0;
						mac_src1_is_signed = 'b0;
						mac_is_widen = 'b0;
						mac_keep_low_bits = 'b0;
						mac_mul_reverse = 'b0;
						is_vsmul = 'b0;
						is_vmac = 'b0;
					end
				endcase
			end
			{1'b1, OPIVX}: begin
				is_vv = 1'b0;
				case (mac_uop_funct6)
					VSMUL_VMVNRR: begin
						mac_src2 = mac_uop_vs2_data;
						mac_src1 = {96'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, mac_uop_rs1_data};
						mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
						mac_src2_is_signed = 1'b1;
						mac_src1_is_signed = 1'b1;
						mac_is_widen = 1'b0;
						mac_keep_low_bits = 1'b0;
						mac_mul_reverse = 1'b0;
						is_vsmul = 1'b1;
						is_vmac = 1'b0;
					end
					default: begin
						mac_src2 = 'b0;
						mac_src1 = 'b0;
						mac_addsrc = 'b0;
						mac_src2_is_signed = 'b0;
						mac_src1_is_signed = 'b0;
						mac_is_widen = 'b0;
						mac_keep_low_bits = 'b0;
						mac_mul_reverse = 'b0;
						is_vsmul = 'b0;
						is_vmac = 'b0;
					end
				endcase
			end
			default: begin
				is_vv = 1'b1;
				mac_src2 = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
				mac_src1 = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
				mac_addsrc = 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
				mac_src2_is_signed = 1'b0;
				mac_src1_is_signed = 1'b0;
				mac_is_widen = 1'b0;
				mac_keep_low_bits = 1'b0;
				mac_mul_reverse = 1'b0;
				is_vsmul = 1'b0;
				is_vmac = 1'b0;
			end
		endcase
	always @(*) begin
		mac_src2_mux = mac_src2;
		case (mac_top_vs_eew)
			3'd3: begin
				mac_src1_mux = (is_vv ? mac_src1 : {8 {mac_src1[15:0]}});
				mac_src2_is_signed_extend = {8 {mac_src2_is_signed, 1'b0}};
				mac_src1_is_signed_extend = {8 {mac_src1_is_signed, 1'b0}};
			end
			3'd4: begin
				mac_src1_mux = (is_vv ? mac_src1 : {4 {mac_src1[31:0]}});
				mac_src2_is_signed_extend = {4 {mac_src2_is_signed, 3'b000}};
				mac_src1_is_signed_extend = {4 {mac_src1_is_signed, 3'b000}};
			end
			default: begin
				mac_src1_mux = (is_vv ? mac_src1 : {16 {mac_src1[7:0]}});
				mac_src2_is_signed_extend = {16 {mac_src2_is_signed}};
				mac_src1_is_signed_extend = {16 {mac_src1_is_signed}};
			end
		endcase
	end
	always @(*)
		for (i = 0; i < 16; i = i + 1)
			begin
				mac8_in0[i * 8+:8] = mac_src2_mux[i * 8+:8];
				mac8_in1[i * 8+:8] = mac_src1_mux[i * 8+:8];
				mac8_in0_is_signed[i] = mac_src2_is_signed_extend[i];
				mac8_in1_is_signed[i] = mac_src1_is_signed_extend[i];
			end
	always @(*) begin
		if (_sv2v_0)
			;
		mac8_en = 'b0;
		case (mac_top_vs_eew)
			3'd2: begin : sv2v_autoblock_1
				reg signed [31:0] i;
				for (i = 0; i < 4; i = i + 1)
					begin
						mac8_en[16 * i] = mac_pipe_data_en_i;
						mac8_en[(16 * i) + 5] = mac_pipe_data_en_i;
						mac8_en[(16 * i) + 10] = mac_pipe_data_en_i;
						mac8_en[(16 * i) + 15] = mac_pipe_data_en_i;
					end
			end
			3'd3: begin : sv2v_autoblock_2
				reg signed [31:0] i;
				for (i = 0; i < 4; i = i + 1)
					begin
						mac8_en[16 * i] = mac_pipe_data_en_i;
						mac8_en[(16 * i) + 1] = mac_pipe_data_en_i;
						mac8_en[(16 * i) + 4] = mac_pipe_data_en_i;
						mac8_en[(16 * i) + 5] = mac_pipe_data_en_i;
						mac8_en[(16 * i) + 10] = mac_pipe_data_en_i;
						mac8_en[(16 * i) + 11] = mac_pipe_data_en_i;
						mac8_en[(16 * i) + 14] = mac_pipe_data_en_i;
						mac8_en[(16 * i) + 15] = mac_pipe_data_en_i;
					end
			end
			3'd4: mac8_en = {64 {mac_pipe_data_en_i}};
		endcase
	end
	generate
		for (_gv_z_1 = 0; _gv_z_1 < 4; _gv_z_1 = _gv_z_1 + 1) begin : cnt_tiles
			localparam z = _gv_z_1;
			for (_gv_x_1 = 0; _gv_x_1 < 4; _gv_x_1 = _gv_x_1 + 1) begin : cnt_src0_axis
				localparam x = _gv_x_1;
				for (_gv_y_1 = 0; _gv_y_1 < 4; _gv_y_1 = _gv_y_1 + 1) begin : cnt_src1_axis
					localparam y = _gv_y_1;
					rvv_backend_mul_unit_mul8 u_mul8(
						.res_o(mac8_out[(((z * 16) + (y * 4)) + x) * 16+:16]),
						.src0_i(mac8_in0[((z * 4) + x) * 8+:8]),
						.src0_is_signed_i(mac8_in0_is_signed[(z * 4) + x]),
						.src1_i(mac8_in1[((z * 4) + y) * 8+:8]),
						.src1_is_signed_i(mac8_in1_is_signed[(z * 4) + y])
					);
					edff_2245F u_mul8_delay(
						.q_o(mac8_out_d1[(((z * 16) + (y * 4)) + x) * 16+:16]),
						.clk_i(clk_i),
						.rst_n_i(rst_n_i),
						.e_i(mac8_en[((z * 16) + (y * 4)) + x]),
						.d_i(mac8_out[(((z * 16) + (y * 4)) + x) * 16+:16])
					);
				end
			end
		end
	endgenerate
	cdffr_62329 u_valid_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.c_i(trap_flush_rvv_i),
		.e_i(mac_pipe_vld_en_i),
		.d_i(rs2mac_uop_valid_i),
		.q_o(rs2mac_uop_valid_d1)
	);
	edff_0A9DE u_addsrc_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(mac_addsrc),
		.q_o(mac_addsrc_d1)
	);
	edff_D401E u_src2_is_signed_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(mac_src2_is_signed),
		.q_o(mac_src2_is_signed_d1)
	);
	edff_D401E u_src1_is_signed_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(mac_src1_is_signed),
		.q_o(mac_src1_is_signed_d1)
	);
	edff_D401E u_is_widen_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(mac_is_widen),
		.q_o(mac_is_widen_d1)
	);
	edff_D401E u_keep_low_bits_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(mac_keep_low_bits),
		.q_o(mac_keep_low_bits_d1)
	);
	edff_D401E u_is_vsmul_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(is_vsmul),
		.q_o(is_vsmul_d1)
	);
	edff_D401E u_mul_reverse_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(mac_mul_reverse),
		.q_o(mac_mul_reverse_d1)
	);
	edff_D401E u_is_vmac_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(is_vmac),
		.q_o(is_vmac_d1)
	);
	edff_E977D u_xrm_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(mac_uop_xrm),
		.q_o(mac_uop_xrm_d1)
	);
	edff_749BE u_eew_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(mac_top_vs_eew),
		.q_o(mac_top_vs_eew_d1)
	);
	edff_A0ABF u_rob_entry_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(mac_uop_rob_entry),
		.q_o(mac_uop_rob_entry_d1)
	);
	edff_59679 u_PC_delay(
		.clk_i(clk_i),
		.rst_n_i(rst_n_i),
		.e_i(!trap_flush_rvv_i & mac_pipe_data_en_i),
		.d_i(mac_uop_pc),
		.q_o(mac_uop_pc_d1)
	);
	assign mac_addsrc_widen_d1 = {2 {mac_addsrc_d1}};
	always @(*)
		for (i = 0; i < 4; i = i + 1)
			begin : tiles_eew8
				for (j = 0; j < 4; j = j + 1)
					begin
						mac_rslt_full_eew8_d1[((i * 4) + j) * 16+:16] = mac8_out_d1[((i * 16) + (j * 5)) * 16+:16];
						mac_rslt_eew8_widen_d1[16 * ((i * 4) + j)+:16] = mac_rslt_full_eew8_d1[((i * 4) + j) * 16+:16];
						mac_rslt_eew8_no_widen_d1[8 * ((i * 4) + j)+:8] = (mac_keep_low_bits_d1 ? mac_rslt_full_eew8_d1[((i * 4) + j) * 16+:8] : mac_rslt_full_eew8_d1[(((i * 4) + j) * 16) + 8+:8]);
						case (mac_uop_xrm_d1)
							2'd3: vsmul_round_incr_eew8_d1[(i * 4) + j] = !mac_rslt_full_eew8_d1[(((i * 4) + j) * 16) + 7] && |mac_rslt_full_eew8_d1[(((i * 4) + j) * 16) + 6-:7];
							2'd2: vsmul_round_incr_eew8_d1[(i * 4) + j] = 'b0;
							2'd1: vsmul_round_incr_eew8_d1[(i * 4) + j] = mac_rslt_full_eew8_d1[(((i * 4) + j) * 16) + 6] && (|mac_rslt_full_eew8_d1[(((i * 4) + j) * 16) + 5-:6] || mac_rslt_full_eew8_d1[(((i * 4) + j) * 16) + 7]);
							default: vsmul_round_incr_eew8_d1[(i * 4) + j] = mac_rslt_full_eew8_d1[(((i * 4) + j) * 16) + 6];
						endcase
						vsmul_sat_eew8_d1[(i * 4) + j] = mac_rslt_full_eew8_d1[(((i * 4) + j) * 16) + 15-:2] == 2'b01;
						vsmul_rslt_eew8_d1[8 * ((i * 4) + j)+:8] = (vsmul_sat_eew8_d1[(i * 4) + j] ? 8'h7f : mac_rslt_full_eew8_d1[(((i * 4) + j) * 16) + 7+:8] + {7'b0000000, vsmul_round_incr_eew8_d1[(i * 4) + j]});
						vmac_mul_add_eew8_no_widen_d1[((i * 4) + j) * 9+:9] = {1'b0, mac_addsrc_d1[8 * ((i * 4) + j)+:8]} + {1'b0, mac_rslt_eew8_no_widen_d1[8 * ((i * 4) + j)+:8]};
						vmac_mul_sub_eew8_no_widen_d1[((i * 4) + j) * 9+:9] = {1'b0, mac_addsrc_d1[8 * ((i * 4) + j)+:8]} - {1'b0, mac_rslt_eew8_no_widen_d1[8 * ((i * 4) + j)+:8]};
						vmac_rslt_eew8_no_widen_d1[8 * ((i * 4) + j)+:8] = (mac_mul_reverse_d1 ? vmac_mul_sub_eew8_no_widen_d1[(((i * 4) + j) * 9) + 7-:8] : vmac_mul_add_eew8_no_widen_d1[(((i * 4) + j) * 9) + 7-:8]);
						vmac_mul_add_eew8_widen_d1[((i * 4) + j) * 17+:17] = {1'b0, mac_addsrc_widen_d1[16 * ((i * 4) + j)+:16]} + {1'b0, mac_rslt_eew8_widen_d1[16 * ((i * 4) + j)+:16]};
						vmac_mul_sub_eew8_widen_d1[((i * 4) + j) * 17+:17] = {1'b0, mac_addsrc_widen_d1[16 * ((i * 4) + j)+:16]} - {1'b0, mac_rslt_eew8_widen_d1[16 * ((i * 4) + j)+:16]};
						vmac_rslt_eew8_widen_d1[16 * ((i * 4) + j)+:16] = (mac_mul_reverse_d1 ? vmac_mul_sub_eew8_widen_d1[(((i * 4) + j) * 17) + 15-:16] : vmac_mul_add_eew8_widen_d1[(((i * 4) + j) * 17) + 15-:16]);
					end
			end
	always @(*) begin
		if (_sv2v_0)
			;
		casex ({is_vmac_d1, mac_is_widen_d1, is_vsmul_d1, mac_is_widen_d1})
			4'b11zz: mac_rslt_eew8_d1 = vmac_rslt_eew8_widen_d1[127:0];
			4'b10zz: mac_rslt_eew8_d1 = vmac_rslt_eew8_no_widen_d1;
			4'b0z1z: mac_rslt_eew8_d1 = vsmul_rslt_eew8_d1;
			4'b0z01: mac_rslt_eew8_d1 = mac_rslt_eew8_widen_d1[127:0];
			4'b0z00: mac_rslt_eew8_d1 = mac_rslt_eew8_no_widen_d1;
			default: mac_rslt_eew8_d1 = 'b0;
		endcase
	end
	assign update_vxsat_eew8_d1 = vsmul_sat_eew8_d1;
	always @(*)
		for (i = 0; i < 4; i = i + 1)
			begin : tiles_eew16
				for (j = 0; j < 2; j = j + 1)
					begin
						mac_rslt_part16_eew16_d1[((2 * i) + j) * 18+:18] = {{2 {mac8_out_d1[((((i * 16) + (j * 10)) + 4) * 16) + 15] && mac_src1_is_signed_d1}}, mac8_out_d1[(((i * 16) + (j * 10)) + 4) * 16+:16]} + {{2 {mac8_out_d1[((((i * 16) + (j * 10)) + 1) * 16) + 15] && mac_src2_is_signed_d1}}, mac8_out_d1[(((i * 16) + (j * 10)) + 1) * 16+:16]};
						mac_rslt_full_eew16_d1[((2 * i) + j) * 32+:32] = {mac8_out_d1[(((i * 16) + (j * 10)) + 5) * 16+:16], mac8_out_d1[((i * 16) + (j * 10)) * 16+:16]} + {{6 {mac_rslt_part16_eew16_d1[(((2 * i) + j) * 18) + 17]}}, mac_rslt_part16_eew16_d1[((2 * i) + j) * 18+:18], 8'b00000000};
						mac_rslt_eew16_widen_d1[32 * ((i * 2) + j)+:32] = mac_rslt_full_eew16_d1[((i * 2) + j) * 32+:32];
						mac_rslt_eew16_no_widen_d1[16 * ((i * 2) + j)+:16] = (mac_keep_low_bits_d1 ? mac_rslt_full_eew16_d1[((i * 2) + j) * 32+:16] : mac_rslt_full_eew16_d1[(((i * 2) + j) * 32) + 16+:16]);
						case (mac_uop_xrm_d1)
							2'd3: vsmul_round_incr_eew16_d1[(i * 2) + j] = !mac_rslt_full_eew16_d1[(((i * 2) + j) * 32) + 15] && |mac_rslt_full_eew16_d1[(((i * 2) + j) * 32) + 14-:15];
							2'd2: vsmul_round_incr_eew16_d1[(i * 2) + j] = 'b0;
							2'd1: vsmul_round_incr_eew16_d1[(i * 2) + j] = mac_rslt_full_eew16_d1[(((i * 2) + j) * 32) + 14] && (|mac_rslt_full_eew16_d1[(((i * 2) + j) * 32) + 13-:14] || mac_rslt_full_eew16_d1[(((i * 2) + j) * 32) + 15]);
							default: vsmul_round_incr_eew16_d1[(i * 2) + j] = mac_rslt_full_eew16_d1[(((i * 2) + j) * 32) + 14];
						endcase
						vsmul_sat_eew16_d1[(i * 2) + j] = mac_rslt_full_eew16_d1[(((i * 2) + j) * 32) + 31-:2] == 2'b01;
						vsmul_rslt_eew16_d1[16 * ((i * 2) + j)+:16] = (vsmul_sat_eew16_d1[(i * 2) + j] ? 16'h7fff : mac_rslt_full_eew16_d1[(((i * 2) + j) * 32) + 15+:16] + {15'b000000000000000, vsmul_round_incr_eew16_d1[(i * 2) + j]});
						vmac_mul_add_eew16_no_widen_d1[((i * 2) + j) * 17+:17] = {1'b0, mac_addsrc_d1[16 * ((i * 2) + j)+:16]} + {1'b0, mac_rslt_eew16_no_widen_d1[16 * ((i * 2) + j)+:16]};
						vmac_mul_sub_eew16_no_widen_d1[((i * 2) + j) * 17+:17] = {1'b0, mac_addsrc_d1[16 * ((i * 2) + j)+:16]} - {1'b0, mac_rslt_eew16_no_widen_d1[16 * ((i * 2) + j)+:16]};
						vmac_rslt_eew16_no_widen_d1[16 * ((i * 2) + j)+:16] = (mac_mul_reverse_d1 ? vmac_mul_sub_eew16_no_widen_d1[(((i * 2) + j) * 17) + 15-:16] : vmac_mul_add_eew16_no_widen_d1[(((i * 2) + j) * 17) + 15-:16]);
						vmac_mul_add_eew16_widen_d1[((i * 2) + j) * 33+:33] = {1'b0, mac_addsrc_widen_d1[32 * ((i * 2) + j)+:32]} + {1'b0, mac_rslt_eew16_widen_d1[32 * ((i * 2) + j)+:32]};
						vmac_mul_sub_eew16_widen_d1[((i * 2) + j) * 33+:33] = {1'b0, mac_addsrc_widen_d1[32 * ((i * 2) + j)+:32]} - {1'b0, mac_rslt_eew16_widen_d1[32 * ((i * 2) + j)+:32]};
						vmac_rslt_eew16_widen_d1[32 * ((i * 2) + j)+:32] = (mac_mul_reverse_d1 ? vmac_mul_sub_eew16_widen_d1[(((i * 2) + j) * 33) + 31-:32] : vmac_mul_add_eew16_widen_d1[(((i * 2) + j) * 33) + 31-:32]);
					end
			end
	always @(*) begin
		if (_sv2v_0)
			;
		casex ({is_vmac_d1, mac_is_widen_d1, is_vsmul_d1, mac_is_widen_d1})
			4'b11zz: mac_rslt_eew16_d1 = vmac_rslt_eew16_widen_d1[127:0];
			4'b10zz: mac_rslt_eew16_d1 = vmac_rslt_eew16_no_widen_d1;
			4'b0z1z: mac_rslt_eew16_d1 = vsmul_rslt_eew16_d1;
			4'b0z01: mac_rslt_eew16_d1 = mac_rslt_eew16_widen_d1[127:0];
			4'b0z00: mac_rslt_eew16_d1 = mac_rslt_eew16_no_widen_d1;
			default: mac_rslt_eew16_d1 = 'b0;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_3
			reg signed [31:0] i;
			for (i = 0; i < 8; i = i + 1)
				update_vxsat_eew16_d1[2 * i+:2] = {vsmul_sat_eew16_d1[i], 1'b0};
		end
	end
	always @(*)
		for (i = 0; i < 4; i = i + 1)
			begin
				mac_rslt_part16_eew32_d1[i * 18+:18] = {{2 {mac8_out_d1[(((i * 16) + 12) * 16) + 15] && mac_src1_is_signed_d1}}, mac8_out_d1[((i * 16) + 12) * 16+:16]} + {{2 {mac8_out_d1[(((i * 16) + 3) * 16) + 15] && mac_src2_is_signed_d1}}, mac8_out_d1[((i * 16) + 3) * 16+:16]};
				mac_rslt_part32_eew32_d1[i * 34+:34] = {{2 {mac8_out_d1[(((i * 16) + 13) * 16) + 15] && mac_src1_is_signed_d1}}, mac8_out_d1[((i * 16) + 13) * 16+:16], mac8_out_d1[((i * 16) + 5) * 16+:16]} + {{2 {mac8_out_d1[(((i * 16) + 7) * 16) + 15] && mac_src2_is_signed_d1}}, mac8_out_d1[((i * 16) + 7) * 16+:16], mac8_out_d1[((i * 16) + 8) * 16+:16]};
				mac_rslt_part48_eew32_d1[i * 50+:50] = {{2 {mac8_out_d1[(((i * 16) + 14) * 16) + 15] && mac_src1_is_signed_d1}}, mac8_out_d1[((i * 16) + 14) * 16+:16], mac8_out_d1[((i * 16) + 6) * 16+:16], mac8_out_d1[((i * 16) + 4) * 16+:16]} + {{2 {mac8_out_d1[(((i * 16) + 11) * 16) + 15] && mac_src2_is_signed_d1}}, mac8_out_d1[((i * 16) + 11) * 16+:16], mac8_out_d1[((i * 16) + 9) * 16+:16], mac8_out_d1[((i * 16) + 1) * 16+:16]};
				mac_rslt_full_eew32_d1[i * 64+:64] = (({mac8_out_d1[((i * 16) + 15) * 16+:16], mac8_out_d1[((i * 16) + 10) * 16+:16], mac8_out_d1[((i * 16) + 2) * 16+:16], mac8_out_d1[(i * 16) * 16+:16]} + {{22 {mac_rslt_part16_eew32_d1[(i * 18) + 17]}}, mac_rslt_part16_eew32_d1[i * 18+:18], 24'b000000000000000000000000}) + {{14 {mac_rslt_part32_eew32_d1[(i * 34) + 33]}}, mac_rslt_part32_eew32_d1[i * 34+:34], 16'b0000000000000000}) + {{6 {mac_rslt_part48_eew32_d1[(i * 50) + 49]}}, mac_rslt_part48_eew32_d1[i * 50+:50], 8'b00000000};
				mac_rslt_eew32_widen_d1[64 * i+:64] = mac_rslt_full_eew32_d1[i * 64+:64];
				mac_rslt_eew32_no_widen_d1[32 * i+:32] = (mac_keep_low_bits_d1 ? mac_rslt_full_eew32_d1[i * 64+:32] : mac_rslt_full_eew32_d1[(i * 64) + 32+:32]);
				case (mac_uop_xrm_d1)
					2'd3: vsmul_round_incr_eew32_d1[i] = !mac_rslt_full_eew32_d1[(i * 64) + 31] && |mac_rslt_full_eew32_d1[(i * 64) + 30-:31];
					2'd2: vsmul_round_incr_eew32_d1[i] = 'b0;
					2'd1: vsmul_round_incr_eew32_d1[i] = mac_rslt_full_eew32_d1[(i * 64) + 30] && (|mac_rslt_full_eew32_d1[(i * 64) + 29-:30] || mac_rslt_full_eew32_d1[(i * 64) + 31]);
					default: vsmul_round_incr_eew32_d1[i] = mac_rslt_full_eew32_d1[(i * 64) + 30];
				endcase
				vsmul_sat_eew32_d1[i] = mac_rslt_full_eew32_d1[(i * 64) + 63-:2] == 2'b01;
				vsmul_rslt_eew32_d1[32 * i+:32] = (vsmul_sat_eew32_d1[i] ? 32'h7fffffff : mac_rslt_full_eew32_d1[(i * 64) + 31+:32] + {31'b0000000000000000000000000000000, vsmul_round_incr_eew32_d1[i]});
				vmac_mul_add_eew32_no_widen_d1[i * 33+:33] = {1'b0, mac_addsrc_d1[32 * i+:32]} + {1'b0, mac_rslt_eew32_no_widen_d1[32 * i+:32]};
				vmac_mul_sub_eew32_no_widen_d1[i * 33+:33] = {1'b0, mac_addsrc_d1[32 * i+:32]} - {1'b0, mac_rslt_eew32_no_widen_d1[32 * i+:32]};
				vmac_rslt_eew32_no_widen_d1[32 * i+:32] = (mac_mul_reverse_d1 ? vmac_mul_sub_eew32_no_widen_d1[(i * 33) + 31-:32] : vmac_mul_add_eew32_no_widen_d1[(i * 33) + 31-:32]);
				vmac_mul_add_eew32_widen_d1[i * 65+:65] = {1'b0, mac_addsrc_widen_d1[64 * i+:64]} + {1'b0, mac_rslt_eew32_widen_d1[64 * i+:64]};
				vmac_mul_sub_eew32_widen_d1[i * 65+:65] = {1'b0, mac_addsrc_widen_d1[64 * i+:64]} - {1'b0, mac_rslt_eew32_widen_d1[64 * i+:64]};
				vmac_rslt_eew32_widen_d1[64 * i+:64] = (mac_mul_reverse_d1 ? vmac_mul_sub_eew32_widen_d1[(i * 65) + 63-:64] : vmac_mul_add_eew32_widen_d1[(i * 65) + 63-:64]);
			end
	always @(*) begin
		if (_sv2v_0)
			;
		casex ({is_vmac_d1, mac_is_widen_d1, is_vsmul_d1, mac_is_widen_d1})
			4'b11zz: mac_rslt_eew32_d1 = vmac_rslt_eew32_widen_d1[127:0];
			4'b10zz: mac_rslt_eew32_d1 = vmac_rslt_eew32_no_widen_d1;
			4'b0z1z: mac_rslt_eew32_d1 = vsmul_rslt_eew32_d1;
			4'b0z01: mac_rslt_eew32_d1 = mac_rslt_eew32_widen_d1[127:0];
			4'b0z00: mac_rslt_eew32_d1 = mac_rslt_eew32_no_widen_d1;
			default: mac_rslt_eew32_d1 = 'b0;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_4
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				update_vxsat_eew32_d1[4 * i+:4] = {vsmul_sat_eew32_d1[i], 3'b000};
		end
	end
	wire [32:1] sv2v_tmp_881B1;
	assign sv2v_tmp_881B1 = mac_uop_pc_d1;
	always @(*) mac2rob_uop_data_o[260-:32] = sv2v_tmp_881B1;
	assign mac2rob_uop_valid_o = rs2mac_uop_valid_d1;
	wire [4:1] sv2v_tmp_72679;
	assign sv2v_tmp_72679 = mac_uop_rob_entry_d1;
	always @(*) mac2rob_uop_data_o[228-:4] = sv2v_tmp_72679;
	wire [1:1] sv2v_tmp_864D9;
	assign sv2v_tmp_864D9 = rs2mac_uop_valid_d1;
	always @(*) mac2rob_uop_data_o[96] = sv2v_tmp_864D9;
	wire [16:1] sv2v_tmp_E43FE;
	assign sv2v_tmp_E43FE = (is_vsmul_d1 ? update_vxsat : 'b0);
	always @(*) mac2rob_uop_data_o[95-:16] = sv2v_tmp_E43FE;
	wire [80:1] sv2v_tmp_4491C;
	assign sv2v_tmp_4491C = 'b0;
	always @(*) mac2rob_uop_data_o[79-:80] = sv2v_tmp_4491C;
	always @(*) begin
		if (_sv2v_0)
			;
		case (mac_top_vs_eew_d1)
			3'd4: begin
				mac2rob_uop_data_o[224-:128] = mac_rslt_eew32_d1;
				update_vxsat = update_vxsat_eew32_d1;
			end
			3'd3: begin
				mac2rob_uop_data_o[224-:128] = mac_rslt_eew16_d1;
				update_vxsat = update_vxsat_eew16_d1;
			end
			default: begin
				mac2rob_uop_data_o[224-:128] = mac_rslt_eew8_d1;
				update_vxsat = update_vxsat_eew8_d1;
			end
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
