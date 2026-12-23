
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_histogram is
end tb_histogram;

architecture Behavioral of tb_histogram is

    constant CLK_PERIOD : time := 10 ns;

    type input_mem_t is array (0 to 127) of std_logic_vector(7 downto 0);
    type hist_data_t is array (0 to 15) of std_logic_vector(31 downto 0);
    type hist_count_t is array (0 to 15) of natural range 0 to 128;

    signal ap_clk   : std_logic := '0';
    signal ap_rst   : std_logic := '1';
    signal ap_start : std_logic := '0';
    signal ap_done  : std_logic;
    signal ap_idle  : std_logic;
    signal ap_ready : std_logic;

    signal input_r_address0 : std_logic_vector(6 downto 0);
    signal input_r_ce0      : std_logic;
    signal input_r_q0       : std_logic_vector(7 downto 0) := (others => '0');

    signal input_mem : input_mem_t := (others => (others => '0'));

    signal hist_bank   : hist_data_t := (others => (others => '0'));
    signal hist_output : hist_data_t;
    signal hist_valid  : std_logic_vector(15 downto 0);

    signal tests_finished : std_logic := '0';

begin

    -- clock generation
    clock_process : process
    begin
        while tests_finished = '0' loop
            ap_clk <= '0';
            wait for CLK_PERIOD / 2;
            ap_clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    -- device under test
    dut : entity work.histogram(behav)
        port map (
            ap_clk   => ap_clk,
            ap_rst   => ap_rst,
            ap_start => ap_start,
            ap_done  => ap_done,
            ap_idle  => ap_idle,
            ap_ready => ap_ready,

            input_r_address0 => input_r_address0,
            input_r_ce0      => input_r_ce0,
            input_r_q0       => input_r_q0,

            hist_0_i  => hist_bank(0),
            hist_0_o  => hist_output(0),
            hist_0_o_ap_vld => hist_valid(0),

            hist_1_i  => hist_bank(1),
            hist_1_o  => hist_output(1),
            hist_1_o_ap_vld => hist_valid(1),

            hist_2_i  => hist_bank(2),
            hist_2_o  => hist_output(2),
            hist_2_o_ap_vld => hist_valid(2),

            hist_3_i  => hist_bank(3),
            hist_3_o  => hist_output(3),
            hist_3_o_ap_vld => hist_valid(3),

            hist_4_i  => hist_bank(4),
            hist_4_o  => hist_output(4),
            hist_4_o_ap_vld => hist_valid(4),

            hist_5_i  => hist_bank(5),
            hist_5_o  => hist_output(5),
            hist_5_o_ap_vld => hist_valid(5),

            hist_6_i  => hist_bank(6),
            hist_6_o  => hist_output(6),
            hist_6_o_ap_vld => hist_valid(6),

            hist_7_i  => hist_bank(7),
            hist_7_o  => hist_output(7),
            hist_7_o_ap_vld => hist_valid(7),

            hist_8_i  => hist_bank(8),
            hist_8_o  => hist_output(8),
            hist_8_o_ap_vld => hist_valid(8),

            hist_9_i  => hist_bank(9),
            hist_9_o  => hist_output(9),
            hist_9_o_ap_vld => hist_valid(9),

            hist_10_i => hist_bank(10),
            hist_10_o => hist_output(10),
            hist_10_o_ap_vld => hist_valid(10),

            hist_11_i => hist_bank(11),
            hist_11_o => hist_output(11),
            hist_11_o_ap_vld => hist_valid(11),

            hist_12_i => hist_bank(12),
            hist_12_o => hist_output(12),
            hist_12_o_ap_vld => hist_valid(12),

            hist_13_i => hist_bank(13),
            hist_13_o => hist_output(13),
            hist_13_o_ap_vld => hist_valid(13),

            hist_14_i => hist_bank(14),
            hist_14_o => hist_output(14),
            hist_14_o_ap_vld => hist_valid(14),

            hist_15_i => hist_bank(15),
            hist_15_o => hist_output(15),
            hist_15_o_ap_vld => hist_valid(15)
        );

    -- synchronous input memory model with one-cycle read latency
    input_memory_model : process(ap_clk)
        variable address_value : integer;
    begin
        if rising_edge(ap_clk) then
            if ap_rst = '1' then
                input_r_q0 <= (others => '0');
            elsif input_r_ce0 = '1' then
                address_value := to_integer(unsigned(input_r_address0));
                input_r_q0 <= input_mem(address_value);
            end if;
        end if;
    end process;

    -- external storage model for the histogram output array
    histogram_storage_model : process(ap_clk)
    begin
        if rising_edge(ap_clk) then
            if ap_rst = '1' then
                hist_bank <= (others => (others => '0'));
            else
                for b in 0 to 15 loop
                    if hist_valid(b) = '1' then
                        hist_bank(b) <= hist_output(b);
                    end if;
                end loop;
            end if;
        end if;
    end process;

    -- stimulus and self-checking tests
    stimulus_process : process

        procedure run_case (
            constant case_name       : in string;
            constant data_values     : in input_mem_t;
            constant expected_values : in hist_count_t
        ) is
            variable actual_value : natural;
        begin
            input_mem <= data_values;
            wait for 1 ns;

            -- apply a one-cycle start pulse
            wait until rising_edge(ap_clk);
            ap_start <= '1';
            wait until rising_edge(ap_clk);
            ap_start <= '0';

            -- wait for the HLS block to finish
            wait until ap_done = '1';
            wait for 1 ns;

            assert ap_ready = '1'
                report case_name & ": ap_ready was not asserted with ap_done"
                severity failure;

            -- print histogram result table
            report "============================================" severity note;
            report case_name severity note;
            report "BIN       EXPECTED       ACTUAL       RESULT" severity note;
            report "--------------------------------------------" severity note;

            -- compare and print all sixteen histogram bins
            for b in 0 to 15 loop

                actual_value := to_integer(unsigned(hist_output(b)));

                if actual_value = expected_values(b) then
                    report integer'image(b) & "         " &
                           integer'image(expected_values(b)) & "              " &
                           integer'image(actual_value) & "            PASS"
                        severity note;
                else
                    report integer'image(b) & "         " &
                           integer'image(expected_values(b)) & "              " &
                           integer'image(actual_value) & "            FAIL"
                        severity note;
                end if;

                assert actual_value = expected_values(b)
                    report case_name & ": mismatch at bin " &
                           integer'image(b) &
                           ", expected " & integer'image(expected_values(b)) &
                           ", received " & integer'image(actual_value)
                    severity failure;

            end loop;

            report "============================================" severity note;
            report case_name & ": PASS" severity note;

            -- reset the DUT and external histogram storage before next case
            ap_rst <= '1';
            wait until rising_edge(ap_clk);
            wait until rising_edge(ap_clk);
            ap_rst <= '0';
            wait until rising_edge(ap_clk);
            wait for 1 ns;

        end procedure;

        variable test_data : input_mem_t;
        variable expected  : hist_count_t;
        variable i         : integer;
        variable lfsr      : unsigned(7 downto 0);

    begin

        -- initial reset
        ap_rst <= '1';
        wait for 30 ns;
        ap_rst <= '0';
        wait for 20 ns;

        assert ap_idle = '1'
            report "DUT did not return to idle after reset"
            severity failure;

        -- test 1: uniform distribution
        -- each value from 0 to 15 appears eight times
        for i in 0 to 127 loop
            test_data(i) := std_logic_vector(to_unsigned(i mod 16, 8));
        end loop;

        expected := (others => 8);
        run_case("test 1 - uniform distribution", test_data, expected);

        -- test 2: all input values are 7
        for i in 0 to 127 loop
            test_data(i) := std_logic_vector(to_unsigned(7, 8));
        end loop;

        expected := (others => 0);
        expected(7) := 128;
        run_case("test 2 - identical values", test_data, expected);

        -- test 3: valid and invalid values are mixed
        for i in 0 to 127 loop
            case (i mod 8) is
                when 0      => test_data(i) := x"00";
                when 1      => test_data(i) := x"0F";
                when 2      => test_data(i) := x"10";
                when 3      => test_data(i) := x"1F";
                when 4      => test_data(i) := x"FF";
                when 5      => test_data(i) := x"01";
                when 6      => test_data(i) := x"0E";
                when others => test_data(i) := x"80";
            end case;
        end loop;

        expected := (others => 0);
        expected(0)  := 16;
        expected(1)  := 16;
        expected(14) := 16;
        expected(15) := 16;
        run_case("test 3 - mixed valid and invalid values", test_data, expected);

        -- test 4: all values are outside the valid range 0 to 15
        for i in 0 to 127 loop
            case (i mod 4) is
                when 0      => test_data(i) := x"10";
                when 1      => test_data(i) := x"7F";
                when 2      => test_data(i) := x"80";
                when others => test_data(i) := x"FF";
            end case;
        end loop;

        expected := (others => 0);
        run_case("test 4 - all invalid values", test_data, expected);

        -- test 5: deterministic pseudo-random eight-bit values
        lfsr := x"A5";
        expected := (others => 0);

        for i in 0 to 127 loop
            lfsr := lfsr(6 downto 0) &
                    (lfsr(7) xor lfsr(5) xor lfsr(4) xor lfsr(3));

            test_data(i) := std_logic_vector(lfsr);

            if lfsr(7 downto 4) = "0000" then
                expected(to_integer(lfsr(3 downto 0))) :=
                    expected(to_integer(lfsr(3 downto 0))) + 1;
            end if;
        end loop;

        run_case("test 5 - deterministic pseudo-random values", test_data, expected);

        tests_finished <= '1';

        report "============================================" severity note;
        report "ALL HISTOGRAM TESTS PASSED" severity note;
        report "============================================" severity note;

        wait;

    end process;

    -- fail the simulation if ap_done is never reached or tests do not finish
    timeout_process : process
    begin
        wait for 20 us;

        assert tests_finished = '1'
            report "Simulation timeout: the testbench did not finish all tests"
            severity failure;

        wait;
    end process;

end Behavioral;
