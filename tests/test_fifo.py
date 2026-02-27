import os
import random
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from cocotb_tools.runner import get_runner


# ============================================================
# PYTEST RUNNER (BUILDS + PICKS DUT)
# ============================================================
def test_async_fifo_runner():

    sim = os.getenv("SIM", "icarus")

    proj_path = Path(__file__).resolve().parent.parent
    sources_path = proj_path / "sources"

    sources = [
        sources_path / "FIFO_top.sv",
        sources_path / "FIFO_memory.sv",
        sources_path / "read_pointer_empty.sv",
        sources_path / "write_pointer_full.sv",
        sources_path / "sync_read_to_write.sv",
        sources_path / "sync_write_to_read.sv",
    ]

    runner = get_runner(sim)

    runner.build(
        sources=sources,
        hdl_toplevel="FIFO_top",
        always=True,
    )

    runner.test(
        hdl_toplevel="FIFO_top",
        test_module="test_fifo",
    )


# ============================================================
# RESET HELPER
# ============================================================
async def reset_dut(dut):

    dut.write_reset_n.value = 0
    dut.read_reset_n.value = 0
    dut.write_increment.value = 0
    dut.read_increment.value = 0
    dut.write_data.value = 0

    await Timer(50, unit="ns")

    dut.write_reset_n.value = 1
    dut.read_reset_n.value = 1

    await Timer(20, unit="ns")


# ============================================================
# BASIC FULL / EMPTY TEST
# ============================================================
@cocotb.test()
async def async_fifo_basic_test(dut):

    cocotb.start_soon(Clock(dut.write_clk, 10, unit="ns").start())
    cocotb.start_soon(Clock(dut.read_clk, 15, unit="ns").start())

    await reset_dut(dut)

    depth = 16  # address_size = 4

    # Fill FIFO
    for i in range(depth):
        await RisingEdge(dut.write_clk)
        dut.write_data.value = i
        dut.write_increment.value = 1

    await RisingEdge(dut.write_clk)
    dut.write_increment.value = 0

    await Timer(50, unit="ns")

    assert dut.write_full.value == 1, "FIFO SHOULD BE FULL"

    # Empty FIFO
    for _ in range(depth):
        await RisingEdge(dut.read_clk)
        dut.read_increment.value = 1

    await RisingEdge(dut.read_clk)
    dut.read_increment.value = 0

    await Timer(50, unit="ns")

    assert dut.read_empty.value == 1, "FIFO SHOULD BE EMPTY"


# ============================================================
# RANDOM ASYNC STRESS TEST
# ============================================================
@cocotb.test()
async def async_fifo_random_test(dut):

    cocotb.start_soon(Clock(dut.write_clk, 10, unit="ns").start())
    cocotb.start_soon(Clock(dut.read_clk, 13, unit="ns").start())

    await reset_dut(dut)

    expected_queue = []

    async def writer():
        for _ in range(50):

            await RisingEdge(dut.write_clk)

            if random.choice([0, 1]):
                data = random.randint(0, 255)
                dut.write_data.value = data
                dut.write_increment.value = 1
            else:
                dut.write_increment.value = 0
                continue

            # Wait 1 cycle for write to commit
            await RisingEdge(dut.write_clk)

            if not dut.write_full.value:
                expected_queue.append(data)

            dut.write_increment.value = 0


    async def reader():
        for _ in range(50):

            await RisingEdge(dut.read_clk)

            if random.choice([0, 1]) and not dut.read_empty.value:

                dut.read_increment.value = 1

                await RisingEdge(dut.read_clk)

                received = int(dut.read_data.value)

                if expected_queue:
                    expected = expected_queue.pop(0)
                    assert received == expected, \
                        f"ASYNC FIFO ORDER ERROR: got {received}, expected {expected}"

                dut.read_increment.value = 0
            else:
                dut.read_increment.value = 0


    # Start concurrent processes
    cocotb.start_soon(writer())
    cocotb.start_soon(reader())

    # Let simulation run
    await Timer(5000, unit="ns")
