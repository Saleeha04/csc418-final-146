FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY target/shopcalc.jar app.jar
ENV REG_NO=sp23-bse-146
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
