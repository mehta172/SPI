`timescale 1ns/1ps

module tb_spi_slave;

    // Testbench signals
    reg         i_sclk;
    reg         i_rst;
//    reg         i_slave_sclk;
    reg         i_slave_cs;
    reg         i_slave_MOSI;
    wire        o_slave_MISO;

    // Instantiate DUT
    spi_slave DUT (
        .i_rst(i_rst),
        .i_sclk(i_sclk),
//        .i_slave_sclk(i_slave_sclk),
        .i_slave_cs(i_slave_cs),
        .i_slave_MOSI(i_slave_MOSI),
        .o_slave_MISO(o_slave_MISO)
    );

    // Clock generation (SPI clock)
initial begin
    i_sclk = 1;
    forever #5 i_sclk = ~i_sclk; // 100 MHz SPI clock (10ns period)
end
    // SPI task to send a 16-bit frame
initial begin
    i_rst = 0;
    i_slave_cs = 1;
    i_slave_MOSI = 0;
    #10
    i_rst = 1;
    i_slave_cs = 1;
    i_slave_MOSI = 0;
    #10
    i_rst = 1;
    i_slave_cs = 0;
    send_byte({8'b00000001, 8'hA5});
    @(posedge i_sclk);
    i_slave_cs = 1;
    #40
    i_slave_cs = 0;
//    @(posedge i_sclk);
    send_byte({8'b10000000, 8'h5A});
    @(posedge i_sclk);
    i_slave_cs = 1;
end

  task send_byte(input [15:0] data);
    integer i;
    begin
      for (i = 15; i >= 0; i = i - 1) begin
        @(posedge i_sclk);
        i_slave_MOSI = data[i];
      end
    end
  endtask

endmodule