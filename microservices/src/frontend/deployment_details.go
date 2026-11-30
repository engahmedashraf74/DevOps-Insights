
package main

import (
	"os"
	"time"

	"github.com/sirupsen/logrus"
)

var deploymentDetailsMap map[string]string
var log *logrus.Logger

func init() {
	initializeLogger()
	loadDeploymentDetails()
}

func initializeLogger() {
	log = logrus.New()
	log.Level = logrus.DebugLevel
	log.Formatter = &logrus.JSONFormatter{
		FieldMap: logrus.FieldMap{
			logrus.FieldKeyTime:  "timestamp",
			logrus.FieldKeyLevel: "severity",
			logrus.FieldKeyMsg:   "message",
		},
		TimestampFormat: time.RFC3339Nano,
	}
	log.Out = os.Stdout
}

func loadDeploymentDetails() {
	podHostname, err := os.Hostname()
	if err != nil {
		log.Errorf("Failed to fetch hostname: %v", err)
	}

	podCluster := os.Getenv("CLUSTER_NAME")
	podZone := os.Getenv("AWS_AVAILABILITY_ZONE")

	deploymentDetailsMap = map[string]string{
		"HOSTNAME":    podHostname,
		"CLUSTERNAME": podCluster,
		"ZONE":        podZone,
	}

	log.WithFields(logrus.Fields{
		"cluster":  podCluster,
		"zone":     podZone,
		"hostname": podHostname,
	}).Debug("Loaded AWS deployment details")
}
