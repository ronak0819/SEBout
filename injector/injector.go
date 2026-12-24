package main

import (
	"fmt"
	"os"
	"os/signal"
	"syscall"
	"time"
)

func main() {
	sebParent := "safeexambrowser.exe"
	sebClient := "safeexambrowser.client"

	fmt.Println("[SEBout] Running setup")
	nDll := setup()
	if nDll == "" {
		fmt.Println("[SEBout::Error] Setup failed, unable to extract required libraries")
		return
	}
	enablePriv()

	fmt.Println("[SEBout] Ready . . .")
	sebPid := findProcessSync(sebParent)

	if sebPid != 0 {
		fmt.Println("[SEBout] Found parent pid")

		time.Sleep(100 * time.Millisecond)
		if err := inject(sebPid, nDll); err != nil {
			fmt.Println("[SEBout::Error] Failed to inject sebout in parent process:", err.Error())
		} else {
			markInjected(sebPid)
		}
	}

	fmt.Println("[SEBout::AutoReInject] Starting watcher")

	go backgroundInject(
		sebClient,
		nDll,
		500*time.Millisecond,
	)

	sigChan := make(chan os.Signal, 1)
	signal.Notify(sigChan, os.Interrupt, syscall.SIGTERM)
	<-sigChan
}
