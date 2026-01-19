# frozen_string_literal: true

# Patch for byebug Frame class to support Ruby 3.4+
#
# In Ruby 3.4, certain core methods have been removed or changed, causing
# NameError when trying to access them via Module#instance_method.
# This patch catches those errors and returns an empty array for parameters.
#
# See: https://github.com/deivid-rodriguez/byebug/issues/XX
module Byebug
  # Monkey-patch for Frame class to add Ruby 3.4+ compatibility
  class Frame
    private

    # Overrides the original c_args method to handle Ruby 3.4+ compatibility
    def c_args
      return [] unless _self.to_s != "main"

      _class.instance_method(_method).parameters
    rescue NameError
      # In Ruby 3.4+, some methods like Kernel#load raise NameError
      # when accessed via instance_method. Return empty array as fallback.
      []
    end

    # Overrides the original ruby_args method to handle Ruby 3.4+ compatibility
    def ruby_args
      meth_name = _binding.eval("__method__")
      return [] unless meth_name

      meth_obj = _class.instance_method(meth_name)
      return [] unless meth_obj

      meth_obj.parameters
    rescue NameError
      # In Ruby 3.4+, some methods raise NameError when accessed via instance_method
      []
    end
  end
end
