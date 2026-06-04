# =============================================================================
# Phase 1 — Pure Human: Grade Calculator
# =============================================================================

print "How many scores? "
count = gets.to_i

scores = []
count.times do |i|
  print "Enter score #{i + 1}: "
  scores << gets.to_f
end

average = scores.sum / scores.size

grade = case average
        when 90..100 then "A"
        when 80...90 then "B"
        when 70...80 then "C"
        when 60...70 then "D"
        else "F"
        end

highest = scores.max
lowest  = scores.min

puts
puts "Results:"
puts "  Average : #{average}"
puts "  Grade   : #{grade}"
puts "  Highest : #{highest}"
puts "  Lowest  : #{lowest}"
