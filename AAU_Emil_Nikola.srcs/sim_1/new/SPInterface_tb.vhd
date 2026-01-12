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

entity SPInterface_tb is
-- empty
end SPInterface_tb;

architecture testbench of SPInterface_tb is

constant c_CLK_PER : time := 10ns;
constant SCLK_PER : time := 0.1us;

constant WIDTH : natural := 16;
constant DIRECTION : natural := 0; -- 0 for LSB

-----------------------------------------------

signal CS_b, SCLK, MISO, MOSI, fr_start, fr_end : STD_LOGIC;
signal clk, fr_err, load_data, rst : std_logic;
signal data_out, data_in : std_logic_vector (WIDTH-1 downto 0);

begin
-- instance of component
SPI : entity work.SPInterface(Behavioral)
    generic map (
    WIDTH => WIDTH,
    DIRECTION => DIRECTION)
    
    port map (
    -- dut => bench
        CS_b => CS_b,
        SCLK => SCLK,
        clk => clk,
        rst => rst,
        MISO => MISO,
        MOSI => MOSI,
        fr_start => fr_start,
        fr_end => fr_end,
        fr_err => fr_err,
        load_data => load_data,
        data_out => data_out,
        data_in => data_in);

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
    
whatevs_data_gen : process
    begin
        MOSI <= '0';
        wait for SCLK_PER/3;
        MOSI <= '1';
        wait for SCLK_PER/3;
    end process;
   
--stimuli process
stimuli : process begin
    -- CS_b, MOSI, load_data a data_in ???,
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 0.1us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 0.2us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 0.3us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 0.4us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 0.5us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 0.6us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 0.7us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 0.8us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 0.9us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.1us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.2us;
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.3us;
    
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.4us;
    
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.5us;
    
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
    
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.7us;
    
    wait;
end process;

end testbench;

