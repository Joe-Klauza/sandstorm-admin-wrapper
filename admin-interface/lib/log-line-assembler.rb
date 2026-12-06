# File::Tail can yield a partial line when it reaches the current end of a
# growing file. Wait for the newline before handing a record to the parser.
class LogLineAssembler
  MAX_RECORD_BYTES = 1024 * 1024 # Includes the line ending.

  def initialize
    reset
  end

  def push(fragment)
    # File::Tail yields at most one LF, at the end of a fragment. Keep dropping
    # an oversized record until that LF so its suffix cannot become a record.
    if @discarding || @pending.bytesize + fragment.bytesize > MAX_RECORD_BYTES
      reset
      @discarding = !fragment.end_with?("\n")
      return
    end

    @pending << fragment
    return unless @pending.end_with?("\n")

    line = @pending
    reset
    line
  end

  def reset
    @pending = String.new(encoding: Encoding::UTF_8)
    @discarding = false
  end
end
