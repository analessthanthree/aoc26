counts = File.read_lines("./input.txt").tally
sorted = counts.to_a.sort_by {|id,count| count}

# Most common: 136963232
puts(sorted.last(3).product(1) {|id,_| id.to_i})

# Least common: 482478000
puts(sorted.first(3).product(1) {|id,_| id.to_i})
