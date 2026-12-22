// CoralNPU M4 | pa_fdsu_ff1 | SV → Verilog
module pa_fdsu_ff1 (
	fanc_shift_num_o,
	frac_bin_val_o,
	frac_num_i
);
	input wire [51:0] frac_num_i;  // 输入 frac num
	output reg [51:0] fanc_shift_num_o;  // 输出 fanc shift num
	output reg [12:0] frac_bin_val_o;  // 输出 frac bin val
	always @(frac_num_i[51:0])
		casez (frac_num_i[51:0])
			52'b1zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h0000;
			52'b01zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fff;
			52'b001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ffe;
			52'b0001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ffd;
			52'b00001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ffc;
			52'b000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ffb;
			52'b0000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ffa;
			52'b00000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ff9;
			52'b000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ff8;
			52'b0000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ff7;
			52'b00000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ff6;
			52'b000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ff5;
			52'b0000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ff4;
			52'b00000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ff3;
			52'b000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ff2;
			52'b0000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ff1;
			52'b00000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1ff0;
			52'b000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fef;
			52'b0000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fee;
			52'b00000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fed;
			52'b000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fec;
			52'b0000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1feb;
			52'b00000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fea;
			52'b000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fe9;
			52'b0000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fe8;
			52'b00000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fe7;
			52'b000000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fe6;
			52'b0000000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fe5;
			52'b00000000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fe4;
			52'b000000000000000000000000000001zzzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fe3;
			52'b0000000000000000000000000000001zzzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fe2;
			52'b00000000000000000000000000000001zzzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fe1;
			52'b000000000000000000000000000000001zzzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fe0;
			52'b0000000000000000000000000000000001zzzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fdf;
			52'b00000000000000000000000000000000001zzzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fde;
			52'b000000000000000000000000000000000001zzzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fdd;
			52'b0000000000000000000000000000000000001zzzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fdc;
			52'b00000000000000000000000000000000000001zzzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fdb;
			52'b000000000000000000000000000000000000001zzzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fda;
			52'b0000000000000000000000000000000000000001zzzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fd9;
			52'b00000000000000000000000000000000000000001zzzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fd8;
			52'b000000000000000000000000000000000000000001zzzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fd7;
			52'b0000000000000000000000000000000000000000001zzzzzzzzz: frac_bin_val_o[12:0] = 13'h1fd6;
			52'b00000000000000000000000000000000000000000001zzzzzzzz: frac_bin_val_o[12:0] = 13'h1fd5;
			52'b000000000000000000000000000000000000000000001zzzzzzz: frac_bin_val_o[12:0] = 13'h1fd4;
			52'b0000000000000000000000000000000000000000000001zzzzzz: frac_bin_val_o[12:0] = 13'h1fd3;
			52'b00000000000000000000000000000000000000000000001zzzzz: frac_bin_val_o[12:0] = 13'h1fd2;
			52'b000000000000000000000000000000000000000000000001zzzz: frac_bin_val_o[12:0] = 13'h1fd1;
			52'b0000000000000000000000000000000000000000000000001zzz: frac_bin_val_o[12:0] = 13'h1fd0;
			52'b00000000000000000000000000000000000000000000000001zz: frac_bin_val_o[12:0] = 13'h1fcf;
			52'b000000000000000000000000000000000000000000000000001z: frac_bin_val_o[12:0] = 13'h1fce;
			52'b0000000000000000000000000000000000000000000000000001: frac_bin_val_o[12:0] = 13'h1fcd;
			52'b0000000000000000000000000000000000000000000000000000: frac_bin_val_o[12:0] = 13'h1fcc;
			default: frac_bin_val_o[12:0] = 13'h0000;
		endcase
	always @(frac_num_i[51:0])
		casez (frac_num_i[51:0])
			52'b1zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = frac_num_i[51:0];
			52'b01zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[50:0], 1'b0};
			52'b001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[49:0], 2'b00};
			52'b0001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[48:0], 3'b000};
			52'b00001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[47:0], 4'b0000};
			52'b000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[46:0], 5'b00000};
			52'b0000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[45:0], 6'b000000};
			52'b00000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[44:0], 7'b0000000};
			52'b000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[43:0], 8'b00000000};
			52'b0000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[42:0], 9'b000000000};
			52'b00000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[41:0], 10'b0000000000};
			52'b000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[40:0], 11'b00000000000};
			52'b0000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[39:0], 12'b000000000000};
			52'b00000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[38:0], 13'b0000000000000};
			52'b000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[37:0], 14'b00000000000000};
			52'b0000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[36:0], 15'b000000000000000};
			52'b00000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[35:0], 16'b0000000000000000};
			52'b000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[34:0], 17'b00000000000000000};
			52'b0000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[33:0], 18'b000000000000000000};
			52'b00000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[32:0], 19'b0000000000000000000};
			52'b000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[31:0], 20'b00000000000000000000};
			52'b0000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[30:0], 21'b000000000000000000000};
			52'b00000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[29:0], 22'b0000000000000000000000};
			52'b000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[28:0], 23'b00000000000000000000000};
			52'b0000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[27:0], 24'b000000000000000000000000};
			52'b00000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[26:0], 25'b0000000000000000000000000};
			52'b000000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[25:0], 26'b00000000000000000000000000};
			52'b0000000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[24:0], 27'b000000000000000000000000000};
			52'b00000000000000000000000000001zzzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[23:0], 28'b0000000000000000000000000000};
			52'b000000000000000000000000000001zzzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[22:0], 29'b00000000000000000000000000000};
			52'b0000000000000000000000000000001zzzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[21:0], 30'b000000000000000000000000000000};
			52'b00000000000000000000000000000001zzzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[20:0], 31'b0000000000000000000000000000000};
			52'b000000000000000000000000000000001zzzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[19:0], 32'b00000000000000000000000000000000};
			52'b0000000000000000000000000000000001zzzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[18:0], 33'b000000000000000000000000000000000};
			52'b00000000000000000000000000000000001zzzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[17:0], 34'b0000000000000000000000000000000000};
			52'b000000000000000000000000000000000001zzzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[16:0], 35'b00000000000000000000000000000000000};
			52'b0000000000000000000000000000000000001zzzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[15:0], 36'b000000000000000000000000000000000000};
			52'b00000000000000000000000000000000000001zzzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[14:0], 37'b0000000000000000000000000000000000000};
			52'b000000000000000000000000000000000000001zzzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[13:0], 38'b00000000000000000000000000000000000000};
			52'b0000000000000000000000000000000000000001zzzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[12:0], 39'b000000000000000000000000000000000000000};
			52'b00000000000000000000000000000000000000001zzzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[11:0], 40'b0000000000000000000000000000000000000000};
			52'b000000000000000000000000000000000000000001zzzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[10:0], 41'b00000000000000000000000000000000000000000};
			52'b0000000000000000000000000000000000000000001zzzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[9:0], 42'b000000000000000000000000000000000000000000};
			52'b00000000000000000000000000000000000000000001zzzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[8:0], 43'b0000000000000000000000000000000000000000000};
			52'b000000000000000000000000000000000000000000001zzzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[7:0], 44'b00000000000000000000000000000000000000000000};
			52'b0000000000000000000000000000000000000000000001zzzzzz: fanc_shift_num_o[51:0] = {frac_num_i[6:0], 45'b000000000000000000000000000000000000000000000};
			52'b00000000000000000000000000000000000000000000001zzzzz: fanc_shift_num_o[51:0] = {frac_num_i[5:0], 46'b0000000000000000000000000000000000000000000000};
			52'b000000000000000000000000000000000000000000000001zzzz: fanc_shift_num_o[51:0] = {frac_num_i[4:0], 47'b00000000000000000000000000000000000000000000000};
			52'b0000000000000000000000000000000000000000000000001zzz: fanc_shift_num_o[51:0] = {frac_num_i[3:0], 48'b000000000000000000000000000000000000000000000000};
			52'b00000000000000000000000000000000000000000000000001zz: fanc_shift_num_o[51:0] = {frac_num_i[2:0], 49'b0000000000000000000000000000000000000000000000000};
			52'b000000000000000000000000000000000000000000000000001z: fanc_shift_num_o[51:0] = {frac_num_i[1:0], 50'b00000000000000000000000000000000000000000000000000};
			52'b0000000000000000000000000000000000000000000000000001: fanc_shift_num_o[51:0] = {frac_num_i[0:0], 51'b000000000000000000000000000000000000000000000000000};
			52'b0000000000000000000000000000000000000000000000000000: fanc_shift_num_o[51:0] = 52'b0000000000000000000000000000000000000000000000000000;
			default: fanc_shift_num_o[51:0] = 52'b0000000000000000000000000000000000000000000000000000;
		endcase
endmodule
