enum Rainbow
  R
  O
  Y
  G
  B
  V
end

# prog = "roygbv".chomp.upcase.chars.map {|c| c.to_s}
# prog = "vbgyor".chomp.upcase.chars.map {|c| c.to_s}
# prog = "vvvvvv".chomp.upcase.chars.map {|c| c.to_s}
prog = File.read("./input.txt").chomp.upcase.chars.map {|c| c.to_s}

# What this is really asking is "what's the next number that is equal to i mod 6 ?"
total = prog.reduce(0) do |acc,i|
  distance = 1
  until (acc + distance) % 6 == Rainbow.parse(i).value
    distance += 1
  end
  acc += distance
end

puts total

# ##########################
# part 2
# ##########################

class Robot
  @prog : Array(String)
  @instructions : Hash(String, Int32)
  def initialize()
    @position = 0
    # @prog = %w[R Y B R Y B]
    # @prog = %w[V R V B V G]
    # @prog = %w[G R O O V Y Y O Y O]
    @prog = File.read("./input.txt").chomp.upcase.chars.map {|c| c.to_s}
    @instructions = @prog.tally()
    Rainbow.names.each do |r|
      @instructions.put_if_absent(r,0)
    end
  end

  def max_move
    pos = @position % 6

    # Check if there are available instructions left to move 6, then 5, and so on
    distance = 6
    until distance == 0
      best_move = (pos + distance) % 6
      return distance if @instructions[Rainbow.from_value(best_move).to_s] > 0
      distance -= 1
    end
    return distance
  end

  def move(distance)
    # Add distance to position
    @position += distance

    # Remove one instruction from available instruction set
    waypoint = Rainbow.from_value(@position % 6)
    @instructions[waypoint.to_s] -= 1
  end

  def run_all_instructions
    while max_move > 0
      move(max_move)
    end
    return @position
  end
end

r = Robot.new
# 6313
puts "Final position: #{r.run_all_instructions}"
