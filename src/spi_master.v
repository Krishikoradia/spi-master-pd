// SPI Master Controller - Mode 0 (CPOL=0, CPHA=0)
// Author: krishi
// Description: Simple SPI master that shifts out 8 bits MSB-first
//              and simultaneously shifts in 8 bits from MISO.

module spi_master #(
    parameter DATA_WIDTH   = 8,
    parameter CLK_DIVIDER  = 4    // SPI clock = system clock / (2*CLK_DIVIDER)
)(
    input  wire                    clk,        // system clock
    input  wire                    rst,        // synchronous active-high reset
    input  wire                    start,      // pulse high to begin a transfer
    input  wire [DATA_WIDTH-1:0]   tx_data,    // byte to send (parallel in)
    output reg  [DATA_WIDTH-1:0]   rx_data,    // byte received (parallel out)
    output reg                     busy,       // high while transfer in progress
    output reg                     sclk,       // SPI clock out
    output reg                     mosi,       // master out, slave in
    input  wire                    miso,       // master in, slave out
    output reg                     cs_n        // chip select, active low
);

    localparam IDLE     = 2'b00;
    localparam TRANSFER  = 2'b01;
    localparam DONE      = 2'b10;

    reg [1:0]  state;
    reg [$clog2(CLK_DIVIDER):0] clk_count;
    reg [3:0]  bit_count;
    reg [DATA_WIDTH-1:0] shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= IDLE;
            sclk      <= 1'b0;
            mosi      <= 1'b0;
            cs_n      <= 1'b1;
            busy      <= 1'b0;
            clk_count <= 0;
            bit_count <= 0;
            rx_data   <= 0;
            shift_reg <= 0;
        end else begin
            case (state)
                IDLE: begin
                    sclk <= 1'b0;
                    cs_n <= 1'b1;
                    busy <= 1'b0;
                    if (start) begin
                        shift_reg <= tx_data;
                        bit_count <= DATA_WIDTH;
                        clk_count <= 0;
                        cs_n      <= 1'b0;
                        busy      <= 1'b1;
                        state     <= TRANSFER;
                    end
                end

                TRANSFER: begin
                    if (clk_count == CLK_DIVIDER - 1) begin
                        clk_count <= 0;
                        sclk      <= ~sclk;

                        if (sclk == 1'b0) begin
                            // rising edge of sclk -> drive MOSI, prep next bit
                            mosi <= shift_reg[DATA_WIDTH-1];
                        end else begin
                            // falling edge of sclk -> sample MISO
                            shift_reg <= {shift_reg[DATA_WIDTH-2:0], miso};
                            bit_count <= bit_count - 1;
                            if (bit_count == 1) begin
                                state <= DONE;
                            end
                        end
                    end else begin
                        clk_count <= clk_count + 1;
                    end
                end

                DONE: begin
                    rx_data <= shift_reg;
                    cs_n    <= 1'b1;
                    busy    <= 1'b0;
                    state   <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
