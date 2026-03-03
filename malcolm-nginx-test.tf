resource "kubernetes_deployment" "malcolm_nginx_test" {
  metadata {
    name      = "malcolm-nginx-test"
    namespace = var.namespace

    labels = {
      app = "malcolm-nginx-test"
    }
  }

  spec {
    replicas = 2

    selector {
      match_labels = {
        app = "malcolm-nginx-test"
      }
    }

    template {
      metadata {
        labels = {
          app = "malcolm-nginx-test"
        }
        annotations = {
          "kubectl.kubernetes.io/restartedAt" = "2026-02-26T14:18:36+01:00"
        }
      }

      spec {
        image_pull_secrets {
          name = "regcred"
        }

        container {
          name              = "web"
          image             = "europe-north1-docker.pkg.dev/chas-devsecops-2026/student-apps/malcolm-nginx-test:latest"
          image_pull_policy = "IfNotPresent"

          port {
            container_port = 80
            protocol       = "TCP"
          }
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      wait_for_rollout,
      spec[0].template[0].spec[0].automount_service_account_token,
      spec[0].template[0].spec[0].enable_service_links,
    ]
  }
}

resource "kubernetes_service" "malcolm_nginx_test" {
  metadata {
    name      = "malcolm-nginx-test"
    namespace = var.namespace

    labels = {
      app = "malcolm-nginx-test"
    }
  }

  spec {
    selector = {
      app = "malcolm-nginx-test"
    }

    port {
      port        = 80
      target_port = 80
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
