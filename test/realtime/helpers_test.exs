defmodule Realtime.HelpersTest do
  use ExUnit.Case, async: true
  doctest Realtime.Helpers

  alias Realtime.Helpers

  describe "cancel_timer/1" do
    test "returns nil when given nil" do
      assert Helpers.cancel_timer(nil) == nil
    end

    test "cancels an active timer and returns remaining time" do
      ref = Process.send_after(self(), :tick, 60_000)
      assert is_integer(Helpers.cancel_timer(ref))
      # Confirm the message was never delivered
      refute_received :tick
    end

    test "returns false for an already-expired timer reference" do
      ref = Process.send_after(self(), :tick, 0)
      # Make sure the timer fired
      assert_receive :tick, 100
      assert Helpers.cancel_timer(ref) == false
    end
  end

  describe "queue_take/2" do
    test "returns empty list and unchanged queue when count is 0" do
      q = :queue.from_list([1, 2, 3])
      assert {[], ^q} = Helpers.queue_take(q, 0)
    end

    test "returns empty list and empty queue for an empty queue" do
      q = :queue.new()
      assert {[], new_q} = Helpers.queue_take(q, 5)
      assert :queue.is_empty(new_q)
    end

    test "takes exactly N items when queue has more than N" do
      q = :queue.from_list([1, 2, 3, 4, 5])
      assert {[3, 2, 1], rest} = Helpers.queue_take(q, 3)
      assert :queue.to_list(rest) == [4, 5]
    end

    test "takes all items when count equals queue size" do
      q = :queue.from_list([:a, :b, :c])
      assert {[:c, :b, :a], rest} = Helpers.queue_take(q, 3)
      assert :queue.is_empty(rest)
    end

    test "takes all items and stops early when count exceeds queue size" do
      q = :queue.from_list([1, 2])
      assert {[2, 1], rest} = Helpers.queue_take(q, 10)
      assert :queue.is_empty(rest)
    end

    test "items are returned in reverse order of removal" do
      # Newest-first accumulation: first item out (1) ends at the tail of the list.
      q = :queue.from_list([1, 2, 3, 4])
      assert {[4, 3, 2, 1], _rest} = Helpers.queue_take(q, 4)
    end

    test "raises when count is negative" do
      q = :queue.from_list([1, 2, 3])

      assert_raise FunctionClauseError, fn ->
        Helpers.queue_take(q, -1)
      end
    end
  end
end
