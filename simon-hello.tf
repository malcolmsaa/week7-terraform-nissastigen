resource "kubernetes_deployment" "simon_hello" {
  metadata {
    name      = "simon-hello"
    namespace = var.namespace

    labels = {
      app = "simon-hello"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "simon-hello"
      }
    }

    template {
      metadata {
        labels = {
          app = "simon-hello"
        }
      }

      spec {
        container {
          name              = "app"
          image             = "europe-north1-docker.pkg.dev/chas-devsecops-2026/student-apps/simon-hello:latest"
          image_pull_policy = "Always"

          port {
            container_port = 8080
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "128Mi"
            }
            limits = {
              cpu    = "200m"
              memory = "256Mi"
            }
          }
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      wait_for_rollout,
      metadata[0].labels,
      spec[0].template[0].spec[0].automount_service_account_token,
      spec[0].template[0].spec[0].enable_service_links,
    ]
  }
}

resource "kubernetes_service" "simon_hello" {
  metadata {
    name      = "simon-hello"
    namespace = var.namespace
  }

  spec {
    selector = {
      app = "simon-hello"
    }

    port {
      port        = 80
      target_port = 8080
      protocol    = "TCP"
    }

    type = "ClusterIP"
  }

  lifecycle {
    ignore_changes = [
      wait_for_load_balancer,
      metadata[0].annotations,
    ]
  }
}
