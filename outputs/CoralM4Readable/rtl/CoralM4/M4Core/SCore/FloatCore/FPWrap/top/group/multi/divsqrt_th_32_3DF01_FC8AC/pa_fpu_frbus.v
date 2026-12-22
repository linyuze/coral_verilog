// CoralNPU M4 | pa_fpu_frbus | SV → Verilog
module pa_fpu_frbus (
	ctrl_frbus_ex2_wb_req_i,
	dp_frbus_ex2_data_i,
	dp_frbus_ex2_fflags_i,
	fdsu_frbus_data_i,
	fdsu_frbus_fflags_i,
	fdsu_frbus_wb_vld_i,
	fpu_idu_fwd_data_o,
	fpu_idu_fwd_fflags_o,
	fpu_idu_fwd_vld_o
);
	input wire ctrl_frbus_ex2_wb_req_i;  // 输入 控制 frbus ex wb 请求
	input [31:0] dp_frbus_ex2_data_i;  // 输入 dp frbus ex 数据
	input [4:0] dp_frbus_ex2_fflags_i;  // 输入 dp frbus ex
	input wire [31:0] fdsu_frbus_data_i;  // 输入 fdsu frbus 数据
	input wire [4:0] fdsu_frbus_fflags_i;  // 输入 fdsu frbus
	input wire fdsu_frbus_wb_vld_i;  // 输入 fdsu frbus wb vld
	output wire [31:0] fpu_idu_fwd_data_o;  // 输出 fpu idu fwd 数据
	output wire [4:0] fpu_idu_fwd_fflags_o;  // 输出 fpu idu fwd
	output wire fpu_idu_fwd_vld_o;  // 输出 fpu idu fwd vld
	reg [31:0] frbus_wb_data;
	reg [4:0] frbus_wb_fflags;
	wire frbus_ex2_wb_vld;
	wire frbus_fdsu_wb_vld;
	wire frbus_wb_vld;
	wire [3:0] frbus_source_vld;
	assign frbus_fdsu_wb_vld = fdsu_frbus_wb_vld_i;
	assign frbus_ex2_wb_vld = ctrl_frbus_ex2_wb_req_i;
	assign frbus_source_vld[3:0] = {2'b00, frbus_ex2_wb_vld, frbus_fdsu_wb_vld};
	assign frbus_wb_vld = frbus_ex2_wb_vld | frbus_fdsu_wb_vld;
	always @(frbus_source_vld[3:0] or fdsu_frbus_data_i[31:0] or dp_frbus_ex2_data_i[31:0] or fdsu_frbus_fflags_i[4:0] or dp_frbus_ex2_fflags_i[4:0])
		case (frbus_source_vld[3:0])
			4'b0001: begin
				frbus_wb_data[31:0] = fdsu_frbus_data_i[31:0];
				frbus_wb_fflags[4:0] = fdsu_frbus_fflags_i[4:0];
			end
			4'b0010: begin
				frbus_wb_data[31:0] = dp_frbus_ex2_data_i[31:0];
				frbus_wb_fflags[4:0] = dp_frbus_ex2_fflags_i[4:0];
			end
			default: begin
				frbus_wb_data[31:0] = {31 {1'b0}};
				frbus_wb_fflags[4:0] = 5'b00000;
			end
		endcase
	assign fpu_idu_fwd_vld_o = frbus_wb_vld;
	assign fpu_idu_fwd_fflags_o[4:0] = frbus_wb_fflags[4:0];
	assign fpu_idu_fwd_data_o[31:0] = frbus_wb_data[31:0];
endmodule
