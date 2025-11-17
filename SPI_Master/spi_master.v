`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/16/2025 01:55:28 PM
// Design Name: 
// Module Name: spi_master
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


module spi_master(
    input wire i_clk,
    input wire i_rst,
    
    input wire [15:0] i_data,
    input wire i_data_valid,
    
    output wire [15:0] o_data,
    output reg o_data_valid,
    
    output wire o_sclk,
    input wire  i_master_miso,
    output wire o_master_mosi,
    output reg o_master_cs
    );
    
    reg [4:0]r_count;
    reg [15:0] r_mosi;
    reg [15:0] r_data;
    reg [4:0] r_rx_data_count;
    reg r_spi_clk;
    
    always@(posedge i_clk or negedge i_rst)begin
        if(!i_rst)begin
            r_spi_clk <= 0;            
        end
        else begin
            r_spi_clk <= ~r_spi_clk;
        end
    end
    
    always@(posedge o_sclk or negedge i_rst)begin
        if(!i_rst)begin
            o_master_cs <= 1;
        end
        else if(i_data_valid)begin
            o_master_cs <= 0;
        end
        else begin
            o_master_cs <= 1;
        end
    end
    
    always@(posedge o_sclk or negedge i_rst)begin
        if(!i_rst)begin
            r_count <= 16;
            r_mosi <= 0;
        end
        else if(i_data_valid)begin
            r_mosi <= i_data;
            r_count <= r_count - 1;
        end
        else begin
            r_count <= 16;
        end
    end
    
    always@(posedge o_sclk or negedge i_rst)begin
        if(!i_rst)begin
            r_data <= 0;
            //r_rx_data_count <= 16;
            o_data_valid <= 0;
        end
        else if(!o_master_cs)begin
           r_rx_data_count <= r_rx_data_count - 1;
           //r_data[r_rx_data_count] <= i_master_miso;
           o_data_valid <= 1;
        end
        else begin
            o_data_valid <= 0;
        end
    end
    
    always@(posedge o_sclk or negedge i_rst)begin
        if(!i_rst)begin
            r_rx_data_count <= 16;
        end
        if(o_data_valid)begin
            r_data[r_rx_data_count] <= i_master_miso;
        end
    end
    
    assign o_data = r_data;
    assign o_master_mosi = (i_data_valid && ~o_master_cs) ? r_mosi[r_count] : 0;
    assign o_sclk = r_spi_clk;
endmodule
