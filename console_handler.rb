class ConsoleHandler < Handler
  def handle(event)
    puts event.formatted
  end
end
