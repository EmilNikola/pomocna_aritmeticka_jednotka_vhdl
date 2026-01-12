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

entity AU_tb is
-- empty
end AU_tb;

architecture testbench of AU_tb is

constant c_CLK_PER : time := 10ns;
constant SCLK_PER : time := 0.1us;

constant WIDTH : natural := 16;
constant DIRECTION : natural := 0; -- 0 for LSB

-----------------------------------------------

signal data_fr1, data_fr2 : STD_LOGIC_VECTOR (WIDTH-1 downto 0);
signal we_data_fr1, we_data_fr2, clk : STD_LOGIC;
signal add_res, mul_res : STD_LOGIC_VECTOR (WIDTH-1 downto 0);

begin
-- instance of component
AU : entity work.arithmetic_unit(Behavioral)
    generic map (
    WIDTH => WIDTH)
       
    port map (
    data_fr1 => data_fr1,
    data_fr2 => data_fr2,
    we_data_fr1 => we_data_fr1,
    we_data_fr2 => we_data_fr2,
    clk => clk,
    add_res => add_res,
    mul_res => mul_res);
    
clk_gen : process
    begin
        clk <= '0';
        wait for c_CLK_PER/2;
        clk <= '1';
        wait for c_CLK_PER/2;
    end process;

stimuli : process begin
    we_data_fr1 <='0';
    we_data_fr2 <='0';
    data_fr1 <= "0000000000000000";
    data_fr2 <= "0000000000000000";
    wait for 3*c_CLK_PER;
    data_fr1 <= "0100000000000000";
    data_fr2 <= "0100000000000000";
    we_data_fr1 <='1';
    we_data_fr2 <='1';
    wait for 3*c_CLK_PER;
    data_fr1 <= "1100000000000000";
    data_fr2 <= "1100000000000000";
    wait for 3*c_CLK_PER;
    data_fr1 <= "1000000000000100";
    data_fr2 <= "1000000000000100";
    wait for 3*c_CLK_PER;
    data_fr1 <= "0000000000000100";
    data_fr2 <= "0000000000000100";
    wait for 3*c_CLK_PER;
    data_fr1 <= "0000000000010000";
    data_fr2 <= "0000000000010000";
    wait for 3*c_CLK_PER;
    data_fr1 <= "0000000001000000";
    data_fr2 <= "0000000001000000";
    wait for 3*c_CLK_PER;
    data_fr1 <= "0000000100000000";
    data_fr2 <= "0000000100000000";
    wait for 3*c_CLK_PER;
    data_fr1 <= "1111111001111111";
    data_fr2 <= "1111111001111111";
    wait for 3*c_CLK_PER;
    data_fr1 <= "1000111111111111";
    data_fr2 <= "0100001000010000";
        wait for 3*c_CLK_PER;
    data_fr1 <= "1110111111011111";
    data_fr2 <= "1111110111111011";
    wait;
    
end process;
    
end testbench;

