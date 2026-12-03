# REAL INPUT
input = File.read_lines("./input.txt", chomp: true)

##############
# Examples with 1 square
##############
# input = [
# "#...#",
# ".....",
# ".....",
# ".....",
# "#...#",
# ]
# input = [
# "#.###",
# ".##.#",
# "##.##",
# ".#.#.",
# ".##.#",
# ]
 
##############
# Examples with 2 squares
##############
# input = [
# "#..#",
# ".##.",
# ".##.",
# "#..#",
# ]
# input = [
# "#...#",
# ".....",
# "..#.#",
# ".....",
# "#.#.#",
# ]

##############
# Examples with 5 squares
##############
# input = [
# "#.#.#",
# ".....",
# "#.#.#",
# ".....",
# "#.#.#",
# ]

##############
# Examples with 30 squares
##############
# input = [
# "#####",
# "#####",
# "#####",
# "#####",
# "#####",
# ]

##############
# Examples with 1 square; including rotated
##############
# input = [
# ".#...",
# "....#",
# ".....",
# "#....",
# "...#.",
# ]
# input = [
# "..#..",
# ".....",
# "#...#",
# ".....",
# "..#..",
# ]

##############
# Examples with 196 squares; including rotated
##############
# input = [
# "#######",
# "#######",
# "#######",
# "#######",
# "#######",
# "#######",
# "#######",
# ]

def part1(input)
  trees = input.map_with_index do |row,j|
    row.split("").map_with_index {|tree,i| {tree,j,i} }
  end

  squares = 0
  rows = trees.size
  cols = trees[0].size

  trees.each_with_index do |row,j|
    row.each_with_index do |tree,i|
      # Skip if this isn't a tree
      next unless tree[0] == "#"

      distance = 0
      # For grid-aligned squares, this covers all the possible corners
      until j+distance+1 > cols-1 || i+distance+1 > rows-1
        distance += 1
        next unless trees[j+distance][i][0] == "#"
        next unless trees[j][i+distance][0] == "#"
        next unless trees[j+distance][i+distance][0] == "#"
        squares += 1
      end
    end
  end

  puts "Part 1: #{squares}"
end

part1(input)

#################
# Part 2
#################

# For part 2, we now have the possibility that the squares are "rotated"
# One way to think about sqaures, including rotated ones, is they are the set of 4 points that can be traversed by starting at one corner (the position vector p0), translating that point by a vector v0, to get a new point (p1). Then, rotate the vector 90 degrees to get a new vector v1 and translate p1 by v1 to get p2, and so on.
# 
# WE CAN THUS FULLY DESCRIBE A SQUARE BY AN INITIAL CORNER AND A TRANSLATION VECTOR!
#
# If points p0 through p3 are all on the map and have a tree, we have a square
#
# One problem to solve is this: given a starting corner p0, what translation vectors v produce new positions p1, p2, p3 that are all on the grid?
#
# To solve these problems, we first need to decide on some conventions:
#
# The "origin" is obviously found at grid point y = 0, x = 0, with y increasing "southward" and x increasing "eastward". E.g. for a 3x3 grid:
# <0,0>, <0,1>, <0,2>
# <1,0>, <1,1>, <1,2>
# <2,0>, <2,1>, <2,2>
#
# The position vectors are of the form <y, x> (or <j, i>, if we're considering position to be synonymous with index)
#
# As we're looping first through each row (j) then column (i), we will only consider initial translation vectors v0 with increasing j and i. This way we don't re-explore previously covered ground.
#
# We need an operation "rotate90" that takes a vector <y,x>.
#
# E.g., rotate90 <2,0> = <0,2>
#
# How do we pull this off? Let's attempt to derive this from first principles?
#
# On a "normal" x-y plane (as opposed to our j-i plane), you can think of vectors as pairs of complex numbers (you can do this with the Crystal stdlib!)
#
# Thus the vector <x,y> is equivalent to the complex number x + yi. As we know, on the complex plane, a 90 degree (counter-clockwise) rotation of a vector on the complex plane is accomplished by multiplying that vector by 0 + 1i. Our new rotated vector is thus:
#
# i * (x + yi) => xi + yi^2 => -y + xi
#
# Interestingly, who gives a shit about a label? Our j-i plane is just a relabled x-y plane where the first axis points south and the second axis points east. Thus, a 90 degree rotation of vector <j,i> in our y-x plane (using "r" as our imaginary unit to avoid confusion) is
#
# r * (j + ir) => jr - i => -i + jr => < -i, j >
#
# Using our <2,0> vector example from above we get:
#
# r * (2 + 0r) => 0 + 2r => <0,2>
#
# Applying this again should give us < -2, 0 >:
#
# r * (0 + 2r) => -2 + 0r => < -2, 0 >
#
# TADA!
#
# Okay so we figured out rotations. This allows us to construct the 4 corners like so:
#
# Initial values
# p0 = p0 = <j, i>
# v0 = v0 = <dj, di>
# p1 = p0 + v0 = <j + dj, i + di>
# v1 = rotate90 v0 = < -di, dj >
# p2 = p1 + v1 = < j + dj - di, i + di + dj >
# v2 = rotate90 v1 = < -dj, -di >
# p3 = p2 + v2 = < j + dj - di -dj, i + di + dj - di> = <j - di, i + dj>
#
# The corners are thus found at:
# p0 = < j, i >
# p1 = < j + dj, i + di>
# p2 = < j + dj - di, i + di + dj >
# p3 = < j - di, i + dj >
# 
# To reiterate: WE CAN THUS FULLY DESCRIBE A SQUARE BY AN INITIAL CORNER AND A TRANSLATION VECTOR!
# 
# The initial values p0 are those positions on the grid that have a tree, this is a solved problem (loop through the rows, then the columns, then check for the string there equalling "#")
#
# How do we find the initial translation vectors v0?
#
# In part 1, since we were working with grid-aligned squares, we added the side length to each p0 coordinate to find the 3 other corners. The corner directly south has the same coordiantes as p0 with the side length added to j. The corner directly east has the same coordinates as p0 with the side length added to i, and the corner directly southeast has the same coordinates as p0 with the side length added to both j and i.
#
# Notice that our positions of the four corners on a rotated square reduces to that of a grid aligned square with dj = side_length, di = 0
#
# In the grid-aligned case, the conditions that a translation vector is valid (no index out of bounds) are as follows:
# j + distance < rows
# i + distance < cols
#
# For a rotated grid, we similarly need to ensure that the coordinates exist on a grid:
#
# conditions for p1
# j + dj < rows
# i + di < cols
#
# conditions for p2
# j + dj - di < rows
# i + di + dj < cols
#
# conditions for p3
# j - di >= 0
# i + dj < cols
#
# The distances dj and di are from the sets:
# dj elm of (j, rows) exclusive
# di elm of (i, cols) exclusive
#
# We can create the different permutations of (dj, di), then select those that satisfy our conditions.
#
# Then, use our formulas to find the corners of each potential square and finally check for a tree at each corner! 
#
# WOO! That was a lot; time to implement

class Forest
  property count_rotated
  @trees : Array(Array(String))
  @rows : Int32
  @cols : Int32

  def initialize(input : Array(String), @count_rotated = false)
    @trees = input.map { |row| row.split("") }
    @rows = @trees.size
    @cols = @trees[0].size
  end

  def valid_translation_vectors(j,i)
    dj_start = 1
    dj_end = @rows-1-j
    djs = Range.new(dj_start,dj_end).to_a

    di_start = 0
    di_end = @cols-1-i
    dis = case @count_rotated
    in true then Range.new(di_start,di_end).to_a
    in false then [0]
    end

    valid_vectors = djs.cartesian_product(dis).select do |dj,di|
      # conditions for p1
      next false unless j + dj < @rows
      next false unless i + di < @cols
      #
      # conditions for p2
      next false unless j + dj - di < @rows
      next false unless i + di + dj < @cols
      #
      # conditions for p3
      next false unless j - di >= 0
      i + dj < @cols
    end
    return valid_vectors
  end

  def count_tree_squares
    count = 0
    Range.new(0, @rows-1).each do |j|
      Range.new(0, @cols-1).each do |i|
        valid_translation_vectors(j,i).each do |dj,di|
          count += 1 if square_of_trees?(j,i,dj,di)
        end
      end
    end
    return count
  end

  # We can define a square with initial position (j,i) and translation vector (dj,di)
  def square_of_trees?(j, i, dj, di)
    # Tree at corner 0?
    return false unless @trees[j][i] == "#"
    # Tree at corner 1?
    return false unless @trees[j+dj][i+di] == "#"
    # Tree at corner 2?
    return false unless @trees[j+dj-di][i+di+dj] == "#"
    # Tree at corner 3? If we've gotten this far and the following statement is true, we have a tree
    return @trees[j-di][i+dj] == "#"
  end

end

forest = Forest.new(input,count_rotated: false)
puts "Part 1 (Round 2!): #{forest.count_tree_squares}"

forest.count_rotated = true
puts "Part 2: #{forest.count_tree_squares}"
