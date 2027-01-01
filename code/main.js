import { UserManager } from "https://esm.sh/oidc-client-ts";

const response = await fetch("./config/config.json", { cache: "no-store" });
if (!response.ok) {
    throw new Error(`Failed to load config.json: ${response.status}`);
}
const cognitoConfig = await response.json();

const region = cognitoConfig.cognito_user_pool_id.split("_")[0];

const cognitoAuthConfig = {
    authority: `https://cognito-idp.${region}.amazonaws.com/${cognitoConfig.cognito_user_pool_id}`,
    client_id: cognitoConfig.cognito_client_id,
    redirect_uri: `${cognitoConfig.cloudfront_url}/full.html`,
    response_type: "code",
    scope: "email openid profile"
};

export const userManager = new UserManager({
    ...cognitoAuthConfig,
});

export async function signOutRedirect() {
    const clientId = cognitoConfig.cognito_client_id;
    const logoutUri = cognitoConfig.cloudfront_url;
    const cognitoDomain = cognitoConfig.cognito_hosted_ui_domain;
    window.location.href = `${cognitoDomain}/logout?client_id=${clientId}&logout_uri=${encodeURIComponent(logoutUri)}`;
}