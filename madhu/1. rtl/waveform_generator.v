This implementation uses a phase accumulator (NCO). The output waveform is selected using wave_select:

00 = Square
01 = Sawtooth
10 = Triangle
11 = Sine



`timescale 1ns/1ps

module waveform_generator #(
    parameter PHASE_WIDTH = 16
)(
    input                    clk,
    input                    rst,
    input                    enable,

    // Frequency control word
    input  [PHASE_WIDTH-1:0] phase_inc,

    // 00 = Square
    // 01 = Sawtooth
    // 10 = Triangle
    // 11 = Sine
    input  [1:0]             wave_select,

    output reg [7:0]         waveform_out
);

    reg [PHASE_WIDTH-1:0] phase_acc;

    reg [7:0] sine_lut [0:15];

    wire [3:0] lut_addr;

    assign lut_addr = phase_acc[PHASE_WIDTH-1 -: 4];

    // 16-point sine lookup table
    initial begin
        sine_lut[0]  = 8'd128;
        sine_lut[1]  = 8'd177;
        sine_lut[2]  = 8'd218;
        sine_lut[3]  = 8'd245;
        sine_lut[4]  = 8'd255;
        sine_lut[5]  = 8'd245;
        sine_lut[6]  = 8'd218;
        sine_lut[7]  = 8'd177;
        sine_lut[8]  = 8'd128;
        sine_lut[9]  = 8'd79;
        sine_lut[10] = 8'd38;
        sine_lut[11] = 8'd11;
        sine_lut[12] = 8'd0;
        sine_lut[13] = 8'd11;
        sine_lut[14] = 8'd38;
        sine_lut[15] = 8'd79;
    end

    // Phase accumulator
    always @(posedge clk) begin

        if (rst) begin
            phase_acc <= {PHASE_WIDTH{1'b0}};
        end

        else if (enable) begin
            phase_acc <= phase_acc + phase_inc;
        end

    end

    // Waveform selection
    always @(*) begin

        case (wave_select)

            // Square wave
            2'b00: begin
                if (phase_acc[PHASE_WIDTH-1])
                    waveform_out = 8'hFF;
                else
                    waveform_out = 8'h00;
            end

            // Sawtooth wave
            2'b01: begin
                waveform_out = phase_acc[PHASE_WIDTH-1 -: 8];
            end

            // Triangle wave
            2'b10: begin
                if (phase_acc[PHASE_WIDTH-1])
                    waveform_out =
                        ~phase_acc[PHASE_WIDTH-2 -: 8];
                else
                    waveform_out =
                        phase_acc[PHASE_WIDTH-2 -: 8];
            end

            // Sine wave
            2'b11: begin
                waveform_out = sine_lut[lut_addr];
            end

            default: begin
                waveform_out = 8'd0;
            end

        endcase

    end

endmodule