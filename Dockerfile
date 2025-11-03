# ---- build stage (Maven Wrapper en Alpine) ----
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /src
COPY . .

# arregla CRLF y permisos del wrapper
RUN apk add --no-cache dos2unix \
 && dos2unix mvnw \
 && chmod +x mvnw

# ahora sí, compila
RUN ./mvnw -q -DskipTests clean package

# ---- runtime stage (Alpine JRE) ----
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

RUN apk add --no-cache curl unzip ca-certificates tzdata && update-ca-certificates

RUN mkdir -p /usr/local/newrelic \
 && curl -fsSL https://download.newrelic.com/newrelic/java-agent/newrelic-agent/current/newrelic-java.zip -o /tmp/nr.zip \
 && unzip -q /tmp/nr.zip -d /tmp \
 && mv /tmp/newrelic/* /usr/local/newrelic/ \
 && rm -rf /tmp/newrelic /tmp/nr.zip

COPY --from=build /src/target/*.jar /app/app.jar

ENV JAVA_TOOL_OPTIONS="-javaagent:/usr/local/newrelic/newrelic.jar"
ENV NEW_RELIC_APP_NAME="new-relic-demo"

EXPOSE 8080
ENTRYPOINT ["java","-jar","/app/app.jar"]