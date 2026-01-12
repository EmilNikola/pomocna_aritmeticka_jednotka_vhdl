----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 24.09.2025 12:19:14
-- Design Name: 
-- Module Name: testbench_klopny_obvod - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Data_interface_tb is
-- empty
end Data_interface_tb;

architecture testbench of Data_interface_tb is

constant CLK_PER : time := 10ns;
constant SCLK_PER : time := 0.1us;

constant WIDTH : natural := 16;
constant TARGET_TIME : time := 1ms;

-----------------------------------------------

signal fr_start, fr_err, fr_end, we_data_fr1, we_data_fr2, wr_data, rst, clk : STD_LOGIC;
signal data_out, add_res, mul_res, data_fr1, data_fr2, data_in : STD_LOGIC_VECTOR ((WIDTH-1) downto 0);

begin
-- instance of component
DATIF : entity work.Data_interface(Behavioral)
    generic map (
    WIDTH => WIDTH,
    CLK_PER => CLK_PER,
    TARGET_TIME => TARGET_TIME)
    
    port map (
    fr_start => fr_start,
    fr_err => fr_err,
    fr_end => fr_end,
    we_data_fr1 => we_data_fr1, --out
    we_data_fr2 => we_data_fr2, --out
    wr_data => wr_data, --out
    rst => rst,
    clk => clk,
    data_out => data_out, --DC
    add_res => add_res, --DC
    mul_res => mul_res, --DC
    data_fr1 => data_fr1, --DC
    data_fr2 => data_fr2, --DC
    data_in => data_in --DC
    );
--clock generator
clk_gen : process
    begin
        clk <= '0';
        wait for c_CLK_PER/2;
        clk <= '1';
        wait for c_CLK_PER/2;
    end process;

sclk_gen : process
    begin
        SCLK <= '0';
        wait for SCLK_PER/2.1;
        SCLK <= '1';
        wait for SCLK_PER/2.1;
    end process;
   
--stimuli process
stimuli : process begin
    -- CS_b, MOSI, load_data a data_in ???,

    
    wait;
end process;

end testbench;

