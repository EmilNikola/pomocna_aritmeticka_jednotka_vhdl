library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity klopny_obvod is
    Port ( sig_in : in STD_LOGIC;
           clk, rst : in STD_LOGIC;
           sig_out : out STD_LOGIC;
           sig_out_comp : out STD_LOGIC);
end klopny_obvod;

architecture Behavioral of klopny_obvod is
signal d_out, sig_xor : STD_LOGIC;
begin

dff : process (clk) begin
    if rising_edge(clk) then
        if (rst = '1') then
            d_out <= '0';
        else
            d_out <= sig_in;
        end if;
    end if;
end process;

sig_xor <= d_out xor sig_in;
sig_out <= sig_in and sig_xor;

sig_out_comp <= sig_xor and not sig_in;

end Behavioral;
