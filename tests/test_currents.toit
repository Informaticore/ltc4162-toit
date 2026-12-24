import .testoiteron
import serial
import test_utils.driver show LTC4162

/** Simulates a chip where one register has the given 16-bit value. */
class FakeCharger extends serial.Registers implements serial.Device:
  register_/int
  value_/int

  constructor .register_ .value_:

  registers -> serial.Registers: return this
  read amount/int -> ByteArray: throw "UNIMPLEMENTED"
  write bytes/ByteArray -> none: throw "UNIMPLEMENTED"

  read_bytes register/int count/int -> ByteArray:
    if register != register_ or count != 2: throw "Wrong register"
    return #[value_ & 0xff, (value_ >> 8) & 0xff]

  write_bytes register/int data/ByteArray -> none:
    throw "UNIMPLEMENTED"

class TestCurrents implements TestCase:

  run:
    test_ibat_charging
    test_ibat_discharging
    test_iin

  test_ibat_charging:
    assertEquals "0.400" (LTC4162 (FakeCharger 0x3d 18555)).ibat

  test_ibat_discharging:
    assertEquals "-0.400" (LTC4162 (FakeCharger 0x3d -18555)).ibat

  test_iin:
    assertEquals "0.400" (LTC4162 (FakeCharger 0x3e 18555)).iin
    // The offset of the amplifier can lead to small negative values.
    assertEquals "-0.001" (LTC4162 (FakeCharger 0x3e -50)).iin
