defmodule NextLS.DistributionTest do
  use ExUnit.Case, async: false

  test "returns CLI args for loopback-only epmd" do
    assert NextLS.Distribution.epmd_args() == ["-address", "127.0.0.1", "-daemon"]
  end

  test "configures Erlang distribution to listen on loopback" do
    previous = Application.get_env(:kernel, :inet_dist_use_interface)
    previous_epmd_address = System.get_env("ERL_EPMD_ADDRESS")

    on_exit(fn ->
      if is_nil(previous) do
        Application.delete_env(:kernel, :inet_dist_use_interface)
      else
        Application.put_env(:kernel, :inet_dist_use_interface, previous)
      end

      if is_nil(previous_epmd_address) do
        System.delete_env("ERL_EPMD_ADDRESS")
      else
        System.put_env("ERL_EPMD_ADDRESS", previous_epmd_address)
      end
    end)

    NextLS.Distribution.configure_loopback!()

    assert Application.get_env(:kernel, :inet_dist_use_interface) == {127, 0, 0, 1}
    assert System.get_env("ERL_EPMD_ADDRESS") == "127.0.0.1"
  end

  test "returns CLI args for spawned runtime nodes" do
    assert NextLS.Distribution.loopback_erl_args() == [
             "--erl",
             "-kernel inet_dist_use_interface {127,0,0,1}"
           ]

    assert NextLS.Distribution.runtime_name_args("nextls-runtime-test") == [
             "--name",
             "nextls-runtime-test@127.0.0.1"
           ]

    assert NextLS.Distribution.runtime_env() == [{~c"ERL_EPMD_ADDRESS", ~c"127.0.0.1"}]
  end

  test "returns node names on loopback" do
    assert Atom.to_string(NextLS.Distribution.node_name("next-ls")) =~ ~r/^next-ls-\d+@127\.0\.0\.1$/
    assert NextLS.Distribution.runtime_node_name("nextls-runtime-test") == :"nextls-runtime-test@127.0.0.1"
  end
end
