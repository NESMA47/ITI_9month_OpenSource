require_relative "event"
require_relative "handler"
require_relative "event_router"
require_relative "console_handler"
require_relative "file_handler"
require_relative "sqlite_handler"
require_relative "html_dashboard_handler"

router  = EventRouter.new
router.register(ConsoleHandler.new)
router.register(FileHandler.new)
sqlite_handler = SQLiteHandler.new
router.register(sqlite_handler)
router.register(HtmlDashboardHandler.new)

past = sqlite_handler.past_events
if past.any?
  puts "\n=== Past Sessions ==="
  past.each do |row|
    type, description, duration, timestamp = row
    puts "  [#{timestamp.split(' ')[0]}] #{type.upcase} — #{description} (#{duration} min)"
  end
end

EVENT_TYPES = {
  1 => :work,
  2 => :study,
  3 => :exercise,
  4 => :meal
}

loop do
  puts
  puts "=== LifeTrack ==="
  puts "1. Log a work session"
  puts "2. Log a study session"
  puts "3. Log an exercise session"
  puts "4. Log a meal"
  puts "5. Exit"
  print "\nChoose an option: "

  choice = gets.to_i

  break if choice == 5

  type = EVENT_TYPES[choice]
  unless type
    puts "Invalid option. Please try again."
    next
  end

  print "Description: "
  description = gets.chomp.strip
  print "Duration (minutes): "
  duration = gets.to_i

  event = Event.new(type: type, description: description, duration: duration)
  router.dispatch(event)
  puts "✓ Event logged."
end
