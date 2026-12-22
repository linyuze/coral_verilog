// 原始实现  hdl/verilog/rvv/design/rvv_backend_lsu_remap.sv
// CoralNPU M4 | rvv_backend_lsu_remap | SV → Verilog
module rvv_backend_lsu_remap (
	mapinfo_valid_i,
	mapinfo_i,
	pop_mapinfo_o,
	lsu_res_valid_i,
	lsu_res_i,
	pop_lsu_res_o,
	result_valid_o,
	result_o,
	ff_tail_index_o,
	result_ready_i,
	trap_valid_rmp2rob_o,
	trap_rob_entry_rmp2rob_o,
	trap_ready_rob2rmp_i
);
	reg _sv2v_0;
	input wire [1:0] mapinfo_valid_i;  // 输入 有效
	input wire [85:0] mapinfo_i;  // 输入 mapinfo
	output wire [1:0] pop_mapinfo_o;  // 输出 pop
	input wire [1:0] lsu_res_valid_i;  // 输入 访存单元 res 有效
	input wire [355:0] lsu_res_i;  // 输入 访存单元 res
	output wire [1:0] pop_lsu_res_o;  // 输出 pop 访存单元 res
	output wire [1:0] result_valid_o;  // 输出 有效
	output wire [521:0] result_o;  // 输出 result
	output wire [9:0] ff_tail_index_o;  // 输出 ff tail 索引
	input wire [1:0] result_ready_i;  // 输入 就绪
	output reg trap_valid_rmp2rob_o;  // 输出 陷阱 有效 rmp rob
	output reg [3:0] trap_rob_entry_rmp2rob_o;  // 输出 陷阱 rob 表项 rmp rob
	input wire trap_ready_rob2rmp_i;  // 输入 陷阱 就绪 rob rmp
	genvar _gv_i_44;
	generate
		for (_gv_i_44 = 0; _gv_i_44 < 2; _gv_i_44 = _gv_i_44 + 1) begin : RES_VALID
			localparam i = _gv_i_44;
			assign result_valid_o[i] = (((mapinfo_valid_i[i] & lsu_res_valid_i[i]) & mapinfo_i[(i * 43) + 10]) & !lsu_res_i[i * 178]) & ((!mapinfo_i[(i * 43) + 5] & lsu_res_i[(i * 178) + 140]) || (mapinfo_i[(i * 43) + 5] & lsu_res_i[(i * 178) + 1]));
		end
		for (_gv_i_44 = 0; _gv_i_44 < 2; _gv_i_44 = _gv_i_44 + 1) begin : GET_RESULT
			localparam i = _gv_i_44;
			assign result_o[(i * 261) + 260-:32] = mapinfo_i[(i * 43) + 42-:32];
			assign result_o[(i * 261) + 228-:4] = mapinfo_i[(i * 43) + 9-:4];
			assign result_o[(i * 261) + 224-:128] = lsu_res_i[(i * 178) + 134-:128];
			assign result_o[(i * 261) + 96] = (!mapinfo_i[(i * 43) + 5] & lsu_res_i[(i * 178) + 140]) & (lsu_res_i[(i * 178) + 139-:5] == mapinfo_i[(i * 43) + 4-:5]);
			assign result_o[(i * 261) + 95-:16] = 'b0;
			assign result_o[(i * 261) + 79-:80] = 'b0;
			assign ff_tail_index_o[i * 5+:5] = lsu_res_i[(i * 178) + 6-:5];
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		trap_valid_rmp2rob_o = 'b0;
		trap_rob_entry_rmp2rob_o = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] j;
			for (j = 0; j < 2; j = j + 1)
				if ((lsu_res_i[j * 178] & lsu_res_valid_i[j]) & mapinfo_valid_i[j]) begin
					trap_valid_rmp2rob_o = 'b1;
					trap_rob_entry_rmp2rob_o = mapinfo_i[(j * 43) + 9-:4];
				end
		end
	end
	generate
		for (_gv_i_44 = 0; _gv_i_44 < 2; _gv_i_44 = _gv_i_44 + 1) begin : GET_POP
			localparam i = _gv_i_44;
			assign pop_mapinfo_o[i] = ((!lsu_res_i[i * 178] & result_valid_o[i]) & result_ready_i[i]) || (((lsu_res_i[i * 178] & mapinfo_valid_i[i]) & lsu_res_valid_i[i]) & trap_ready_rob2rmp_i);
			assign pop_lsu_res_o[i] = pop_mapinfo_o[i];
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
