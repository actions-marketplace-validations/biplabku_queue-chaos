package time

import "syscall"

// queue-chaos: shift this process's wall clock by $QC_SKEW (e.g. "90s") to simulate a host whose clock is ahead.
var qcSkew = func() Duration {
	s, ok := syscall.Getenv("QC_SKEW")
	if !ok || s == "" {
		return 0
	}
	d, err := ParseDuration(s)
	if err != nil {
		return 0
	}
	return d
}()

func Now() Time { return nowReal().Add(qcSkew) }
