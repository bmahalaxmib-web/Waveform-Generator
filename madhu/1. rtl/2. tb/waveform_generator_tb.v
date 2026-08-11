`timescale 1ns/1ps

module waveform_generator_tb;

    reg clk;
    reg rst;
    reg enable;

    reg [15:0] phase_inc;
    reg [1:0]  wave_select;

    wire [7:0] waveform_out;

    waveform_generator #(
        .PHASE_WIDTH(16)
    ) dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .phase_inc(phase_inc),
        .wave_select(wave_select),
        .waveform_out(waveform_out)
    );

    // 50 MHz clock
    always #10 clk = ~clk;

    // Print waveform samples
    always @(posedge clk) begin
        if (enable) begin
            $display(
                "TIME=%0t ns | WAVE=%0d | PHASE=%04h | OUTPUT=%3d (0x%02h)",
                $time,
                wave_select,
                dut.phase_acc,
                waveform_out,
                waveform_out
            );
        end
    end

    initial begin

        $dumpfile("waveform_generator.vcd");
        $dumpvars(0, waveform_generator_tb);

        clk        = 1'b0;
        rst        = 1'b1;
        enable     = 1'b0;
        phase_inc  = 16'h1000;
        wave_select = 2'b00;

        #100;

        rst    = 1'b0;
        enable = 1'b1;

        // -------------------------------
        // Square wave
        // -------------------------------

        wave_select = 2'b00;

        $display("----------------------------------------");
        $display("          SQUARE WAVE TEST");
        $display("----------------------------------------");

        #1000;

        // -------------------------------
        // Sawtooth wave
        // -------------------------------

        wave_select = 2'b01;

        $display("----------------------------------------");
        $display("         SAWTOOTH WAVE TEST");
        $display("----------------------------------------");

        #1000;

        // -------------------------------
        // Triangle wave
        // -------------------------------

        wave_select = 2'b10;

        $display("----------------------------------------");
        $display("          TRIANGLE WAVE TEST");
        $display("----------------------------------------");

        #1000;

        // -------------------------------
        // Sine wave
        // -------------------------------

        wave_select = 2'b11;

        $display("----------------------------------------");
        $display("            SINE WAVE TEST");
        $display("----------------------------------------");

        #1000;

        $display("----------------------------------------");
        $display("       SIMULATION COMPLETE");
        $display("----------------------------------------");

        $finish;

    end

endmodule