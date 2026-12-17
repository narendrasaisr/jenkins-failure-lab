// =============================================================================
// Jenkinsfile — WORKING declarative pipeline for the failure-investigation lab.
//
// This is the "good" pipeline. Point a Pipeline job at this file and the build
// goes green. Each stage prints a clear, beginner-friendly message.
//
// Stages: Checkout -> Validate -> Build -> Test -> Package
//         -> Deploy (local lab dir) -> Post-build verification
// =============================================================================

pipeline {
    agent any

    options {
        timestamps()
        // Keep the console readable and builds bounded.
        timeout(time: 10, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '15'))
    }

    environment {
        // Simulated semantic version derived from the build number.
        APP_VERSION   = "1.0.${BUILD_NUMBER}"
        // Where the "deployment" lands. Mapped to ./evidence/deploy on the host.
        DEPLOY_DIR    = "/var/lab-deploy"
        // Name of the packaged artifact.
        ARTIFACT_NAME = "app-${APP_VERSION}.tar.gz"
    }

    stages {

        stage('Checkout') {
            steps {
                echo '==> [Checkout] Getting the source code...'
                checkout scm
                echo '==> [Checkout] Source checked out.'
            }
        }

        stage('Validate') {
            steps {
                echo '==> [Validate] Checking the workspace layout...'
                sh '''
                    set -e
                    test -f app/index.html
                    test -f app/test.sh
                    echo "[Validate] Required files are present."
                '''
            }
        }

        stage('Build') {
            steps {
                echo "==> [Build] Producing build output for version ${APP_VERSION}..."
                sh '''
                    set -e
                    rm -rf build
                    mkdir -p build
                    # Inject the real version into a copy of the page (simulated build step).
                    sed "s/APP_VERSION/'"${APP_VERSION}"'/g" app/index.html > build/index.html
                    echo "[Build] Wrote build/index.html"
                '''
            }
        }

        stage('Test') {
            steps {
                echo '==> [Test] Running the sample-app validation test...'
                sh '''
                    set -e
                    chmod +x app/test.sh
                    ./app/test.sh
                '''
            }
        }

        stage('Package') {
            steps {
                echo "==> [Package] Creating artifact ${ARTIFACT_NAME}..."
                sh '''
                    set -e
                    tar -czf "'"${ARTIFACT_NAME}"'" -C build index.html
                    echo "[Package] Created '"${ARTIFACT_NAME}"'"
                '''
                archiveArtifacts artifacts: "${ARTIFACT_NAME}", fingerprint: true
            }
        }

        stage('Deploy to local lab directory') {
            steps {
                echo "==> [Deploy] Deploying to local lab dir ${DEPLOY_DIR}..."
                sh '''
                    set -e
                    mkdir -p "${DEPLOY_DIR}"
                    cp build/index.html "${DEPLOY_DIR}/index.html"
                    echo "${APP_VERSION}" > "${DEPLOY_DIR}/VERSION"
                    echo "[Deploy] Deployed version ${APP_VERSION} to ${DEPLOY_DIR}"
                '''
            }
        }

        stage('Post-build verification') {
            steps {
                echo '==> [Verify] Confirming the deployment...'
                sh '''
                    set -e
                    test -f "${DEPLOY_DIR}/index.html"
                    DEPLOYED_VERSION="$(cat "${DEPLOY_DIR}/VERSION")"
                    test "${DEPLOYED_VERSION}" = "${APP_VERSION}"
                    echo "[Verify] Deployed version matches: ${DEPLOYED_VERSION} ✅"
                '''
            }
        }
    }

    post {
        success {
            echo "✅ SUCCESS: version ${APP_VERSION} built, tested and deployed."
        }
        failure {
            echo "❌ FAILURE: check the Console Output above to find the failing stage."
        }
        always {
            echo '==> Pipeline finished. Cleaning workspace build dir.'
            sh 'rm -rf build || true'
        }
    }
}
