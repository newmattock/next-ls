defmodule NextLS.Distribution do
  @moduledoc false

  @loopback {127, 0, 0, 1}
  @loopback_host "127.0.0.1"
  @loopback_erl "-kernel inet_dist_use_interface {127,0,0,1}"

  def epmd_args do
    ["-address", @loopback_host, "-daemon"]
  end

  def configure_loopback! do
    Application.put_env(:kernel, :inet_dist_use_interface, @loopback)
    System.put_env("ERL_EPMD_ADDRESS", @loopback_host)
  end

  def node_name(prefix) do
    :"#{prefix}-#{System.system_time()}@#{@loopback_host}"
  end

  def loopback_erl_args do
    ["--erl", @loopback_erl]
  end

  def runtime_name_args(name) do
    ["--name", "#{name}@#{@loopback_host}"]
  end

  def runtime_node_name(name) do
    :"#{name}@#{@loopback_host}"
  end

  def runtime_env do
    [{~c"ERL_EPMD_ADDRESS", ~c"127.0.0.1"}]
  end
end
