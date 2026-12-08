#define N 2  // 2 (resp. 3) - requires setting max_depth to 12000 (resp. 22000)
#define B 2
byte mutexE = 1;
byte mutexL = 1;
byte barrier = 0;
byte barrier2 = 0;

byte c[N]; // array for counting cycles
byte enter = 0;
byte leaving = 0;

inline acquire(s) {
    skip;
end1: atomic {
        s > 0;
        s--;
    }
}

inline release(s, n) {
   s = s + n;   // release n permits at once (this used to add only 1)
}

active [N] proctype P() {
    byte i;
    byte j;
    byte k;


    for (i: 1..100) {
        // Entry section
        acquire(mutexE);
        enter++;
        if
        :: (enter == B) ->
            release(barrier, B);
            enter = 0;
        :: else -> skip
        fi;
        release(mutexE, 1);

        // Barrier synchronization: the last thread to arrive released exactly
        // B permits, and each thread takes one. (Taking one and handing it
        // back left spare permits that let threads run ahead next cycle.)
        acquire(barrier);

        // Critical Section
        c[_pid] = c[_pid] + 1;
        printf("%d reached at cycle %d\n", _pid, c[_pid]);

        // Assertion: No thread should get more than one cycle ahead of any
        // other. (c[j] <= c[k] for every pair is too strict: it fails as soon
        // as one thread passes the barrier before the others, which is fine.)
        atomic {
            for (j: 0.. N-1) {
                for (k: 0.. N-1) {
                    if
                    :: (j != k) -> assert(c[j] <= c[k] + 1);
                    :: else -> skip
                    fi;
                }
            }
        }

        // Exit section
        printf("%d leaves at cycle %d\n", _pid, c[_pid]);

        // Leaving section
        acquire(mutexL);
        leaving++;
        if
        :: (leaving == B) ->
            release(barrier2, B);
            leaving = 0;
        :: else -> skip
        fi;
        release(mutexL, 1);

        // Barrier2 synchronization (same pattern as the first barrier)
        acquire(barrier2);
    }
}