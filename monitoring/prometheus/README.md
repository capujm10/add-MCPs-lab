# Prometheus Monitoring

## Purpose

This folder is reserved for Prometheus configuration and documentation.
Prometheus will collect metrics from Kubernetes components and lab workloads.

## Future implementation goals

- Define scrape targets for lab applications.
- Configure service discovery for Kubernetes resources.
- Add alerting rules for key failure conditions.

## Expected Kubernetes integrations

- ServiceMonitor resources or Pod annotations for metric scraping.
- PrometheusRules for alerting.
- Metrics endpoints exposed by troubleshooting lab services.
