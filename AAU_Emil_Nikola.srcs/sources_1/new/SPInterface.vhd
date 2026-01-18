library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity SPInterface is
    Generic ( WIDTH : natural := 16;
              DIRECTION : natural := 0);              
          
    Port ( CS_b : in STD_LOGIC;
           SCLK : in STD_LOGIC;
           MISO : out STD_LOGIC;
           MOSI : in STD_LOGIC;
           clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           
           fr_start : out STD_LOGIC;
           fr_end : out STD_LOGIC;
           fr_err : out STD_LOGIC;
           data_out : out STD_LOGIC_VECTOR (WIDTH-1 downto 0);
           data_in : in STD_LOGIC_VECTOR (WIDTH-1 downto 0);
           load_data : in STD_LOGIC);
end SPInterface;

architecture Behavioral of SPInterface is

-- signaly pro detekci hrany chipselect
signal ris_edg_csb : STD_LOGIC;
signal fall_edg_csb : STD_LOGIC;

-- signaly pro detekci hrany sclk
signal ris_edg_sclk : STD_LOGIC;
signal fall_edg_sclk : STD_LOGIC;

-- counter signaly
signal counter_present, counter_next : std_logic_vector(4 downto 0) := "00000";
signal counter_en, counter_en_next : std_logic;
signal rst_c : STD_LOGIC;
signal mem : STD_LOGIC;

-- signaly na synchronizaci inputu
signal SCLK_meta, SCLK_sync : std_logic;
signal CS_b_meta, CS_b_sync : std_logic;
signal MOSI_meta, MOSI_sync : std_logic;

-- pomocny signal pro fr_err
signal true_end, true_end_reg : std_logic;

begin

-- DETEKTOR HRANY CHIPSELECT ----------------------------------

edg_detect_csb : entity work.klopny_obvod(Behavioral)
    port map(
        -- dut => bench
        -- inputs
        sig_in => CS_b_sync,
        clk => clk,
        rst => rst,
        -- outputs
        sig_out => ris_edg_csb,
        sig_out_comp => fall_edg_csb);

-- DETEKTOR HRANY CLOCK ----------------------------------

edg_detect_sclk : entity work.klopny_obvod(Behavioral)
    port map(
        -- dut => bench
        --inputs
        sig_in => SCLK_sync,
        clk => clk,
        rst => rst,
        -- outputs
        sig_out => ris_edg_sclk,
        sig_out_comp => fall_edg_sclk);

-- MOSI SERIALIZER A DESERIALIZER ----------------------------

MOSI_deser : entity work.deserializer(Behavioral)
    generic map (
      WIDTH => WIDTH,
      DIRECTION => DIRECTION)
    
    port map (
      stream => MOSI_sync,
      shift_en => CS_b_sync,
      clk => clk,
      rst => rst,
      data => data_out,
      ris_edg_sclk => ris_edg_sclk);

MISO_ser : entity work.serializer(Behavioral)
    generic map (
      WIDTH => WIDTH,
      DIRECTION => DIRECTION)
     
    port map (
      load_en => load_data,
      shift_en => CS_b_sync,
      clk => clk,
      reset => rst,
      stream => MISO,
      data => data_in,
      fall_edg_sclk => fall_edg_sclk);
        
-- frame check
frame_check_seq : process (clk) begin
    if rising_edge(clk) then
        if (rst = '1') then
            mem <= '0';
            counter_en <= '0';
            true_end <= '0';
            counter_present <= "00000";
        else
            mem <= CS_b_sync;
            counter_en <= counter_en_next;
            true_end <= true_end_reg;
            if (rst_c = '1') then
                counter_present <= (others=>'0');
            else
                counter_present <= counter_next;
            end if;
        end if;
    end if;
end process;

frame_check_comb : process (ris_edg_sclk, CS_b_sync, counter_present, counter_en, true_end, mem) begin
    rst_c <= '0';
    counter_en_next <= counter_en;
    counter_next <= counter_present;
    true_end_reg <= true_end;
    if (counter_present = "10000") then
        true_end_reg <= '0';
        rst_c <= '1';
        counter_en_next <= '0';
    else
        if (CS_b_sync = '1') then
            counter_en_next <= '1';
            --if (ris_edg_sclk = '1') then
                true_end_reg <= '1';
            --end if;
            rst_c <= '1';
        elsif (ris_edg_sclk = '1') then
            if (mem = '0' and CS_b_sync = '0' and counter_en = '1') then
                counter_next <= counter_present + 1;
            else
                true_end_reg <= '1';
            end if;
        else
            counter_next <= counter_present;
        end if;    
    end if;
end process;

-- signaly na detekci framu

windows : process (fall_edg_csb, ris_edg_csb, true_end) begin
    fr_start <= fall_edg_csb;
    fr_end <= ris_edg_csb;
    fr_err <= '0';
    if (true_end = '0' and ris_edg_csb = '1') then
        fr_err <= '1';
    end if;
end process;

-- synchronizace inputu

SCLK_sych : process (clk) begin
    if rising_edge(clk) then
        if (rst = '1') then
            SCLK_meta <= '0';
            SCLK_sync <= '0';
        else
            SCLK_meta <= SCLK;
            SCLK_sync <= SCLK_meta;
        end if;
    end if;
end process;

CS_b_sych : process (clk) begin
    if rising_edge(clk) then
        if (rst = '1') then
            CS_b_meta <= '1';
            CS_b_sync <= '1';
        else
            CS_b_meta <= CS_b;
            CS_b_sync <= CS_b_meta;
        end if;
    end if;
end process;

MOSI_sych : process (clk) begin
    if rising_edge(clk) then
        if (rst = '1') then
            MOSI_meta <= '0';
            MOSI_sync <= '0';
        else
            MOSI_meta <= MOSI;
            MOSI_sync <= MOSI_meta;
        end if; 
    end if;
end process;
    
end Behavioral;
