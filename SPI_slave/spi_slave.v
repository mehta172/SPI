`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/05/2025 06:28:25 PM
// Designer Name: Tushar Mehta
// Module Name: spi_slave.v
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module spi_slave(
    input wire i_rst,
    input wire i_sclk,
//    input wire i_slave_sclk,
    input wire i_slave_cs,
    input wire i_slave_MOSI,
    output wire o_slave_MISO
    );
    
    wire i_slave_sclk;
    reg [4:0] r_count;
    wire [7:0] w_address;
    wire [7:0] w_store_data;
    reg flag;
    reg [7:0] r_store_data;
    reg [7:0] mem [15:0];
    
    reg [15:0] shift_reg;
    wire w_write_en;
    reg w_read_en;


always@(posedge i_slave_sclk or negedge i_rst)begin
    if(!i_rst)begin
        shift_reg <= 'hx;
    end
    else if(!i_slave_cs)begin
        shift_reg <= {shift_reg[14:0], i_slave_MOSI};
    end
    else begin
        shift_reg <= 'hx;
    end
end 

always@(posedge i_slave_sclk or negedge i_rst)begin
    if(!i_rst)begin
        r_count <= 16;
    end
    else if(i_slave_cs)begin
        r_count <= 16;
    end
    else begin
        r_count <= r_count - 1;                  
    end
end

assign i_slave_sclk = (!i_slave_cs) ? i_sclk : 0;
assign w_address = (r_count == 5'h00) ? shift_reg[15:8] : w_address; 
assign w_store_data = r_count == 5'h00 ? shift_reg[7:0] : w_store_data; 
assign w_write_en = r_count == 5'h00 ? (shift_reg[15] == 0): 1'b0; 


always@(*) begin
    if(shift_reg[0] && r_count == 5'h0f) 
        w_read_en = 1;
    else if (i_slave_cs)
        w_read_en = 0;
end

always@(posedge i_slave_sclk or negedge i_rst)begin
    if(!i_rst)begin
        r_store_data <= 0;
    end
    else if(w_write_en)begin
        mem[w_address[3:0]] <= w_store_data;
    end
    else if(w_read_en)begin
        r_store_data <= mem[w_address[3:0]];
    end
    else begin
        r_store_data <= r_store_data << 1;
    end
end    

assign o_slave_MISO = (~i_slave_cs && (r_count <= 7)) ? r_store_data[r_count]: 1'bz;  

    
endmodule