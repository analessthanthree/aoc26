
barcodes = [
"rgbrgbrgbr",
"?rv",
"o??v???y",
"??bg?v??",
"??b?????",
"???",
]

barcodes = File.read_lines "input.txt"

def solution(barcodes)
  total_instructions = 0
  barcodes.each do |b|
    barcode = b.chars
    # pp! barcode

    # set of unique colors
    colors = barcode.reject('?').uniq
    # Number of unique colors
    unique_colors = colors.size
    # pp! unique_colors

    if unique_colors == 0
      total_instructions += 1
    end

    # Initialize the position sets
    positions = Hash(Char,Array(Int32)).new
    colors.each {|c| positions[c] = Array(Int32).new}

    # Populate the position sets
    barcode.each_with_index do |c,i|
      next if c == '?'
      positions[c] << i
    end
    # pp! positions

    # Initialize the modulus sets
    moduli = Hash(Char,Set(Int32)).new
    colors.reject('?').each {|c| moduli[c] = Set(Int32).new}
  
    instruction_set_size = unique_colors
    mutually_disjoint_sets = false
    until mutually_disjoint_sets
      # Populate the modulus sets
      positions.reject('?').each do |key,value|
        moduli[key] = value.map(&.modulo instruction_set_size).to_set
      end

      # Check that the modulus sets are mutually disjoint; i.e. all pairs of sets are disjoint
      mutually_disjoint_sets = moduli
        .keys
        .combinations(2)
        .reduce(true) do |acc, keys|
          acc && moduli[keys[0]].&(moduli[keys[1]]).empty?
        end

      # pp! instruction_set_size
      # pp! moduli
      # pp! mutually_disjoint_sets

      instruction_set_size += 1 unless mutually_disjoint_sets
    end
    total_instructions += instruction_set_size
    # puts ""
  end

  # pp! total_instructions
  return total_instructions
end

# Part 1: 7931
puts "Part 1: #{solution(barcodes)}"

# # Part 2 example
# example = [
# "rro??",
# "?g",
# "?g???",
# "??r?????",
# "??g?",
# "??",
# "yy?v?o",
# "???v",
# "b?g??",
# "?y??v?or",
# "????r?o",
# "??",
# "?????",
# "?r??v?r",
# ]
# reduced = [example.reduce("") {|acc,b| acc + b.chomp}]
# pp! reduced
# # Reduces to:
# # ?r??v?r???????????r?o?y??v?orb?g?????vyy?v?o????g???r??????g????grro??
 
# solution(reduced)

# Part 2, oops we've gotta join all the lines!: 1591
reduced = [barcodes.reduce("") {|acc,b| acc + b.chomp}]
puts "Part 2: #{solution(reduced)}"
