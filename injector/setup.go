package main

import (
	"bytes"
	"fmt"
	"os"
	"path/filepath"
)

func setup() string {
	temp := os.TempDir()
	nDllPath := filepath.Join(temp, "sebout.dll")
	mDllPath := filepath.Join(temp, "seboutcore.dll")

	fmt.Printf("[SEBout] Extracting %s\n", nDllPath)
	if err := extractDll(seboutDll, nDllPath); err != nil {
		fmt.Printf("[SEBout::Error] Failed to extract sebout: %v\n", err)
		return ""
	}

	fmt.Printf("[SEBout] Extracting %s\n", mDllPath)
	if err := extractDll(seboutcoreDll, mDllPath); err != nil {
		fmt.Printf("[SEBout::Error] Failed to extract seboutcore: %v\n", err)
		return ""
	}

	return nDllPath
}

func extractDll(data []byte, destPath string) error {
	if dir := filepath.Dir(destPath); dir != "." && dir != "" {
		if err := os.MkdirAll(dir, 0755); err != nil {
			return err
		}
	}

	if existingData, err := os.ReadFile(destPath); err == nil {
		if bytes.Equal(existingData, data) {
			return nil
		}
	}

	return os.WriteFile(destPath, data, 0755)
}
