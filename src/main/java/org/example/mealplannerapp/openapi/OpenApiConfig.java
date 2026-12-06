package org.example.mealplannerapp.openapi;

import io.swagger.v3.oas.annotations.OpenAPIDefinition;
import io.swagger.v3.oas.annotations.enums.SecuritySchemeType;
import io.swagger.v3.oas.annotations.info.Info;
import io.swagger.v3.oas.annotations.security.*;
import org.springframework.context.annotation.Configuration;

@Configuration
@OpenAPIDefinition(
        security = @SecurityRequirement(name = "keycloak"),
        info = @Info(
                title = "Meal Planner API",
                version = "1.0",
                description = "Create foods and exercises, plan meals for the whole week, and calculate prices and nutrients."
        ))
@SecurityScheme(
        name = "keycloak",
        type = SecuritySchemeType.OAUTH2,
        flows = @OAuthFlows(
                authorizationCode = @OAuthFlow(
                        authorizationUrl = "${keycloak.public-url}/realms/mealplanner-app/protocol/openid-connect/auth",
                        tokenUrl = "${keycloak.public-url}/realms/mealplanner-app/protocol/openid-connect/token",
                        scopes = @OAuthScope(name = "openid")
                )
        )
)
public class OpenApiConfig {

}