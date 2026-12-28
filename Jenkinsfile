// The GitHub Actions pipeline (.github/workflows/ci.yml) written for Jenkins.
//
// The machine that runs it needs Ruby, Node.js, Java and the Android SDK, a phone or a running
// emulator, and the Jenkins label "android". The PROFILE parameter picks a profile from cucumber.yml.

pipeline {
    agent { label 'android' }

    parameters {
        choice(name: 'PROFILE', choices: ['ci', 'main', 'home', 'gestures', 'custom', 'learning'], description: 'Which scenarios to run')
        string(name: 'UDID', defaultValue: '', description: 'Serial from "adb devices"; empty means any device')
    }

    options {
        timeout(time: 60, unit: 'MINUTES')
        disableConcurrentBuilds() // one phone can run one test at a time
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    triggers {
        cron('H 3 * * 1') // Mondays, like the GitHub workflow
    }

    stages {
        stage('Install') {
            steps {
                sh 'bundle install'
                sh 'npm ci'
            }
        }
        stage('Checks without a device') {
            steps {
                sh 'bundle exec rake'
            }
        }
        stage('Is a device connected?') {
            steps {
                // Fail here with a clear message, not later in the first scenario.
                sh 'adb devices | grep -w device || { echo "No device: start an emulator or connect a phone"; exit 1; }'
            }
        }
        stage('Scenarios') {
            steps {
                sh 'scripts/run-android-tests.sh "$PROFILE"'
            }
            post {
                always {
                    junit testResults: 'reports/junit/*.xml', allowEmptyResults: true
                    archiveArtifacts artifacts: 'reports/**', allowEmptyArchive: true
                }
            }
        }
    }
}
