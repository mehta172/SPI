module spi_master_tb();
    reg i_clk;
    reg i_rst;
    
    reg [15:0] i_data;
    reg i_data_valid;
    
    wire [15:0] o_data;
    wire o_data_valid;
    
    wire o_sclk;
    reg i_master_miso;
    wire o_master_mosi;
    wire o_master_cs;
    
    spi_master inst_spi_master(.i_clk(i_clk), .i_rst(i_rst), .i_data(i_data),
                               .i_data_valid(i_data_valid), .o_data(o_data),
                               .o_data_valid(o_data_valid), .o_sclk(o_sclk),
                               .i_master_miso(i_master_miso), .o_master_mosi(o_master_mosi),
                               .o_master_cs(o_master_cs)
                               );
    initial begin
        i_clk = 0;
        forever #10 i_clk = ~i_clk;
    end
    
    initial begin
        i_rst = 0;
        i_data_valid = 0;
        #20
        i_rst = 1;
        i_data_valid = 1;
        //@(posedge o_sclk);
        i_data = 16'h00A5;
        
        //i_data_valid = 1;
        //@(posedge o_sclk);
        send_byte({8'h00000001, 8'h5A});
        @(posedge o_sclk);
        i_data_valid = 0;
    end
  task send_byte(input [15:0] data);
    integer i;
    begin
      for (i = 15; i >= 0; i = i - 1) begin
        @(posedge o_sclk);
        i_master_miso = data[i];
      end
    end
  endtask    
    
    
    
endmodule 