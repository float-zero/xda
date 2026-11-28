# SPDX-License-Identifier: Apache-2.0
# Normalize the pinned OpenHarmony ISAPI model for the XS ERB backend.
require 'json'

module AbcXS
  VERSION = '24.0.0.0'
  REVISION = '6b3a0de5e971b667a1e46e17283595df67a99f0b'
  YAML_SHA = '690d960793e07d18c94d81a644e916592bb29962c48c7e2f5f48376989f530f9'
  PAGE_SIZE = 48
  REFERENCES = {
    method_id: 'Method', type_id: 'Type', field_id: 'Field',
    string_id: 'String', literalarray_id: 'LiteralArray'
  }.freeze

  Field = Struct.new(:kind, :width, :reference, :bit) do
    def symbol
      kind == 'Reference' ? "Reference#{reference}#{width}" : "#{kind}#{width}"
    end

    def schema
      if reference
        "AbcField.Reference(AbcReferenceField { kind = operand.ReferenceKind.#{reference}, width = #{width}u })"
      else
        "AbcField.#{kind}(#{width}u)"
      end
    end

    def signed?
      kind == 'Signed' || kind == 'Branch'
    end

    def read
      at = "start + #{bit / 8}u"
      low = case width
            when 4 then "((bytes[#{at}] as USize >> #{bit % 8}u) & 15u)"
            when 8 then "bytes[#{at}] as USize"
            when 16 then "codec.read_u16(bytes, #{at})"
            else "codec.read_u32(bytes, #{at})"
            end
      if kind == 'Register'
        "operand.Operand.Register(#{low})"
      elsif reference
        "operand.Operand.Reference(operand.ReferenceKind.#{reference}, #{low})"
      else
        high = width == 64 ? "codec.read_u32(bytes, start + #{bit / 8 + 4}u)" : '0u'
        "operand.Operand.Immediate(word.Word64.make(#{high}, #{low}), #{signed?}, #{width}u)"
      end
    end

    def check(index)
      value = "values[#{index}u]"
      case kind
      when 'Register' then "codec.register(#{value}, #{width}u)"
      when 'Reference' then "codec.reference(#{value}, operand.ReferenceKind.#{reference}, #{width}u)"
      when 'Branch' then "codec.branch(#{value}, #{width}u, pc)"
      else "codec.immediate(#{value}, #{signed?}, #{width}u)"
      end
    end

    def write(index)
      at = "start + #{bit / 8}u"
      raw = "field#{index}.raw.lo"
      case width
      when 4
        ["bytes[#{at}] = (bytes[#{at}] as USize | (#{raw} << #{bit % 8}u)) as UByte;"]
      when 8
        ["bytes[#{at}] = #{raw} as UByte;"]
      when 16, 32
        ["codec.write_u#{width}(bytes, #{at}, #{raw});"]
      when 64
        ["codec.write_u32(bytes, #{at}, #{raw});",
         "codec.write_u32(bytes, start + #{bit / 8 + 4}u, field#{index}.raw.hi);"]
      end
    end
  end

  Form = Struct.new(:code, :name, :size, :fields, :writes_acc) do
    def symbol
      "#{name.gsub(/[^a-zA-Z0-9_]/, '_')}_#{format('%04X', code)}"
    end

    def layout
      fields.empty? ? 'Empty' : fields.map(&:symbol).join('_')
    end

    def branch_slot
      fields.index { |field| field.kind == 'Branch' } || fields.size
    end
  end

  module_function

  def field(op, jump, header_bits)
    kind = if op.reg?
             'Register'
           elsif op.id?
             'Reference'
           elsif op.imm? && op.is_float_imm?
             'FloatBits'
           elsif op.imm? && op.is_signed_imm?
             jump ? 'Branch' : 'Signed'
           elsif op.imm? && op.is_unsigned_imm?
             'Unsigned'
           else
             raise "unsupported operand #{op.name}:#{op.type}"
           end
    reference = REFERENCES.fetch(op.name) if op.id?
    bit = op.offset - header_bits
    width = op.width
    if bit.negative? || ![4, 8, 16, 32, 64].include?(width) ||
       (width == 4 ? (bit % 4 != 0) : (bit % 8 != 0)) ||
       (width == 64 && kind != 'FloatBits') || (kind == 'FloatBits' && width != 64)
      raise "unsupported operand encoding #{op.name}:#{op.type} at bit #{op.offset} with width #{width}"
    end
    Field.new(kind, width, reference, bit)
  end

  def forms
    raise "unsupported dynamic ISA #{Panda.version}" unless Panda.version == VERSION

    forms = Panda.instructions.map do |instruction|
      if instruction.format.prefixed? != !instruction.prefix.nil?
        raise "invalid prefix in #{instruction.sig}"
      end
      # ISAPI represents the primary opcode in the low byte, matching the
      # order written by its little-endian emitter. XDA's form identity puts
      # the prefix in the high byte so decode lookups use (prefix, opcode).
      upstream_code = instruction.opcode_idx
      code = instruction.prefix ? ((upstream_code & 255) << 8) | (upstream_code >> 8) : upstream_code
      header_bits = instruction.prefix ? 16 : 8
      fields = instruction.operands.sort_by(&:offset).map { |op| field(op, instruction.jump?, header_bits) }
      next_bit = 0
      fields.each do |item|
        raise "gap or overlap in #{instruction.sig}" unless item.bit == next_bit

        next_bit += item.width
      end
      if fields.size > 6 || fields.count { |item| item.kind == 'Branch' } != (instruction.jump? ? 1 : 0) ||
         next_bit + header_bits != instruction.format.size * 8
        raise "invalid operand layout for #{instruction.sig}"
      end
      Form.new(code, instruction.mnemonic, instruction.format.size, fields, instruction.acc_write?)
    end
    raise 'duplicate ABC opcode' unless forms.map(&:code).uniq.size == forms.size

    forms.sort_by(&:code)
  end
end
