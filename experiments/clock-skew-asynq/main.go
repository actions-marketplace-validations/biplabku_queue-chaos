package main

import (
	"context"
	"fmt"
	"os"
	"strconv"
	"time"

	"github.com/hibiken/asynq"
)

func main() {
	r := asynq.RedisClientOpt{Addr: "redis:6379"}
	name := os.Getenv("HOSTNAME_TAG")
	switch os.Args[1] {
	case "now":
		fmt.Println(time.Now().UTC().Format(time.TimeOnly))
	case "enqueue":
		n, _ := strconv.Atoi(os.Args[2])
		c := asynq.NewClient(r)
		defer c.Close()
		for i := 0; i < n; i++ {
			if _, err := c.Enqueue(asynq.NewTask("long", []byte(fmt.Sprintf("%d:%s", i, os.Args[3]))),
				asynq.MaxRetry(5), asynq.Timeout(30*time.Minute)); err != nil {
				panic(err)
			}
		}
		fmt.Println("enqueued", n)
	case "serve":
		srv := asynq.NewServer(r, asynq.Config{Concurrency: 4})
		mux := asynq.NewServeMux()
		mux.HandleFunc("long", func(ctx context.Context, t *asynq.Task) error {
			var id, secs int
			fmt.Sscanf(string(t.Payload()), "%d:%d", &id, &secs)
			fmt.Printf("%s START %d\n", name, id)
			select {
			case <-time.After(time.Duration(secs) * time.Second):
				fmt.Printf("%s END %d\n", name, id)
				return nil
			case <-ctx.Done():
				fmt.Printf("%s CANCELED %d err=%v\n", name, id, ctx.Err())
				return ctx.Err()
			}
		})
		if err := srv.Run(mux); err != nil {
			panic(err)
		}
	}
}
