//! Keeping an object's state on the thread that made it

use std::mem::ManuallyDrop;
use std::ops::Deref;
use windows::Win32::System::Threading::GetCurrentThreadId;

/// State that only the thread that made it may use
///
/// Windows gives each thread that takes text input a text service of its own, and COM keeps every
/// call to it on that thread, so the state needs no locks. The `windows` crate still asks for
/// state that any thread could use. This satisfies it by checking the thread instead: using the
/// state from another one panics, which [`guard`][crate::guard::guard] turns into an error.
///
/// Dropping it on another thread leaks the state, since a panic there would end the app.
#[derive(Debug)]
pub struct OwnerThread<T> {
    /// Windows' own number for the thread, which can be read even while the thread is ending
    owner: u32,
    state: ManuallyDrop<T>,
}

// SAFETY: only the thread that made the state can reach it or drop it
unsafe impl<T> Send for OwnerThread<T> {}
// SAFETY: only the thread that made the state can reach it or drop it
unsafe impl<T> Sync for OwnerThread<T> {}

impl<T> OwnerThread<T> {
    /// Tie `state` to the current thread
    pub fn new(state: T) -> Self {
        OwnerThread {
            owner: current_thread(),
            state: ManuallyDrop::new(state),
        }
    }
}

impl<T> Deref for OwnerThread<T> {
    type Target = T;

    fn deref(&self) -> &T {
        assert_eq!(current_thread(), self.owner, "used from another thread");
        &self.state
    }
}

impl<T> Drop for OwnerThread<T> {
    fn drop(&mut self) {
        if current_thread() == self.owner {
            // SAFETY: the state is not used again
            unsafe { ManuallyDrop::drop(&mut self.state) };
        }
    }
}

fn current_thread() -> u32 {
    // SAFETY: the call has no requirements
    unsafe { GetCurrentThreadId() }
}

#[cfg(test)]
mod tests {
    use super::OwnerThread;
    use crate::guard::guard;
    use std::cell::Cell;
    use std::rc::Rc;
    use std::thread;
    use windows::Win32::Foundation::E_UNEXPECTED;

    #[test]
    fn another_thread_gets_an_error() {
        let count = OwnerThread::new(Cell::new(1));
        let result = thread::scope(|scope| {
            scope
                .spawn(|| {
                    guard(|| {
                        count.set(2);
                        Ok(())
                    })
                })
                .join()
        });
        let error = result.expect("the panic is caught").expect_err("refused");
        assert_eq!(error.code(), E_UNEXPECTED);
        assert_eq!(count.get(), 1);
    }

    #[test]
    fn the_state_is_only_dropped_on_its_own_thread() {
        let state = Rc::new(());
        drop(OwnerThread::new(Rc::clone(&state)));
        assert_eq!(Rc::strong_count(&state), 1);

        let owned = OwnerThread::new(Rc::clone(&state));
        thread::spawn(move || drop(owned))
            .join()
            .expect("dropping elsewhere is harmless");
        assert_eq!(Rc::strong_count(&state), 2);
    }
}
