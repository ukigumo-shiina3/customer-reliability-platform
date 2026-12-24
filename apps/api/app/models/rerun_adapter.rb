# How to ask an observed service to run a job again. An adapter has
#   rerun(event, key:) -> the event that reports the result
# and must do the work at most once per key.
module RerunAdapter
  def self.for(data_source)
    case data_source.rerun_adapter
    when "simulated" then Simulated.new(data_source)
    else raise ArgumentError, "no way to rerun jobs of data source #{data_source.id}"
    end
  end
end
