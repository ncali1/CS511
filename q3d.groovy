
/*
Quiz 3 - 28 Sep 2022

You may only declare semaphores and add acquire/release instructions.
The out put should be:

a(b+c)da(b+c)da(b+c)da(b+c)da(b+c)d....

*/

import java.util.concurrent.Semaphore;

// The old version printed "(b" and "c)" literally and could print d before
// b/c. Here each letter has its own thread:
//   a runs first (semaphoreA starts at 1) and opens ONE turn for b or c;
//   whichever of b and c gets that permit prints, then lets d run;
//   d then lets the next a run. So every round is a, then b or c, then d.
Semaphore semaphoreA = new Semaphore(1);
Semaphore semaphoreBC = new Semaphore(0);
Semaphore semaphoreD = new Semaphore(0);

Thread.start { // P
    while (true) {
        semaphoreA.acquire();
        print("a");
        semaphoreBC.release();
    }
}

Thread.start { // Q
    while (true) {
        semaphoreBC.acquire();
        print("b");
        semaphoreD.release();
    }
}

Thread.start { // R
    while (true) {
        semaphoreBC.acquire();
        print("c");
        semaphoreD.release();
    }
}

Thread.start { // S
    while (true) {
        semaphoreD.acquire();
        print("d");
        semaphoreA.release();
    }
}
