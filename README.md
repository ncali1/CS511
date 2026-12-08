# CS 511 - Concurrent Programming (Erlang, Promela, Groovy)

Erlang message-passing exercises, Promela models checked with SPIN, and Groovy semaphore quizzes.

## How to run

```bash
erlc bar.erl && erl -noshell -eval 'bar:start(4,2), timer:sleep(100), halt().'
spin -a cb.pml && gcc -o pan pan.c && ./pan
groovy q3c.groovy
```

## Projects

| Project | Changes | Checked |
|---|---|---|
| echo.erl | 1 fix | Builds a spanning tree with 4 edges over the 5 nodes. |
| bar.erl, barWlate.erl | 2 fixes | With 4 patriots, exactly 2 of 3 jets enter; after it gets late all jets enter. |
| mk_barrier.erl | 1 fix | 3 of 3 processes pass the barrier. |
| pc.erl | 1 fix | - |
| constrings.erl | 1 fix | Client receives `hello`. |
| tr.erl | 1 fix | - |
| gg.erl, b.erl (from placeholder.erl) | 1 fix | - |
| cb.pml | 3 fixes | SPIN: 0 errors over the full state space (the original failed at depth 31); a deliberately broken barrier is still caught. |
| q3c.groovy, q3d.groovy, test.groovy | 3 fixes | Both produced about a million characters that all match the target patterns. |

## Changes in detail

The original code and structure were kept; each item below says what was wrong and what was done.

### echo.erl - echo algorithm (spanning tree)

- Unfinished and did not compile (a list used as a PID, an unbound `W`, the initiator turning into a non-initiator, the reply counter never increased). Completed it following the comments.

*Checked:* Builds a spanning tree with 4 edges over the 5 nodes.

### bar.erl, barWlate.erl - Patriots and Jets bar

- The server was spawned with two arguments but takes one, and patriots sent a bare atom while the server waited for a misspelled `{partiots}`, so no jet ever got in.
- `barWlate`: the 'late' state was a separate function (`server1`) so `server(Delta, true)` had nothing to match.

*Checked:* With 4 patriots, exactly 2 of 3 jets enter; after it gets late all jets enter.

### mk_barrier.erl - reusable barrier

- Released processes by sending to a tuple `{PID}` instead of the PID, which crashed the coordinator.

*Checked:* 3 of 3 processes pass the barrier.

### pc.erl - producers and consumers

- Spawned P consumers instead of C; the stop messages lacked the sender and never matched; finished producers/consumers never changed the item count.

### constrings.erl - concatenating strings per client

- Strings were attached to the server's own PID, so no client got any; the result variable was already bound, so the server crashed with `badmatch`.

*Checked:* Client receives `hello`.

### tr.erl - token ring

- After sending, a node stayed a sender and re-sent the same payload on every pass; forwarded messages kept the wrong origin.

### gg.erl, b.erl (from placeholder.erl)

- `placeholder.erl` held two modules in one file, which Erlang cannot compile; split into `gg.erl` and `b.erl`.

### cb.pml - cyclic barrier model

- `release(s, n)` added 1 instead of n.
- Each thread took a permit and handed it back, leaving spare permits that let threads run ahead in the next cycle.
- The assertion `c[j] <= c[k]` is stricter than the barrier guarantees (it fails as soon as one thread passes first); it now checks that no thread is more than one cycle ahead.

*Checked:* SPIN: 0 errors over the full state space (the original failed at depth 31); a deliberately broken barrier is still caught.

### q3c.groovy, q3d.groovy, test.groovy - semaphore quizzes

- q3c printed `abc` once and deadlocked; now prints only `abc*abc*...`.
- q3d printed literal `(b` and `c)` and allowed `d` before `b`/`c`; now prints `a(b|c)d` repeated.
- test.groovy was a copy of q3c with a syntax error.

*Checked:* Both produced about a million characters that all match the target patterns.
