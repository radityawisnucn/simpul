package httpapi

import (
	"context"
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

type AuthService interface {
	Register(context.Context, auth.RegisterInput) (auth.Session, error)
	Login(context.Context, auth.LoginInput) (auth.Session, error)
	Refresh(ctx context.Context, raw string, c auth.Client, ua string) (auth.Session, error)
	Logout(ctx context.Context, raw string) error
	SwitchSpace(ctx context.Context, raw string, to uuid.UUID, c auth.Client, ua string) (auth.Session, error)
	Spaces(ctx context.Context, userID uuid.UUID) ([]auth.Space, error)
	CreateSpace(ctx context.Context, userID uuid.UUID, name string) (auth.Space, error)
	DeleteSpace(ctx context.Context, userID, id uuid.UUID) error
	Me(ctx context.Context, userID uuid.UUID) (auth.Profile, error)
	UpdateProfile(ctx context.Context, userID uuid.UUID, in auth.ProfileUpdate) (auth.Profile, error)
	GoogleSignIn(ctx context.Context, idToken, demoToken string, c auth.Client, ua string) (auth.Session, error)
	SetPassword(ctx context.Context, userID uuid.UUID, current *string, newPassword string) error
	RequestPasswordReset(ctx context.Context, email string) error
	ResetPassword(ctx context.Context, email, code, newPassword string) error
	DeleteAccount(ctx context.Context, userID uuid.UUID, in auth.DeleteInput) error
}

type AccessTokens interface {
	ParseAccess(string) (uuid.UUID, error)
}

type DemoStarter interface {
	StartDemo(ctx context.Context, c auth.Client, ua string) (auth.Session, error)
}

const refreshCookie = "simpul_refresh"

// client checks X-Client before it reaches the database, where an unknown value would fail a CHECK.
func client[T ~string](x T) (auth.Client, error) {
	c := auth.Client(x)
	if c != auth.ClientAndroid && c != auth.ClientWeb {
		return "", &auth.ValidationError{Fields: []auth.FieldError{{Field: "X-Client", Code: "INVALID"}}}
	}
	return c, nil
}

func userAgent(ctx context.Context) string { return ctx.(*gin.Context).Request.UserAgent() }

// sessionResponse puts the refresh token in the body for Android and in the cookie for web.
func (s *server) sessionResponse(c auth.Client, sess auth.Session) SessionJSONResponse {
	r := SessionJSONResponse{Body: Session{
		AccessToken: sess.AccessToken, AccessTokenExpiresAt: sess.AccessExpiresAt, User: toMe(sess.User),
	}}
	if c == auth.ClientWeb {
		cookie := s.cookie(sess.RefreshToken, int(auth.RefreshTTL.Seconds()))
		r.Headers.SetCookie = &cookie
	} else {
		r.Body.RefreshToken = &sess.RefreshToken
	}
	return r
}

func (s *server) cookie(value string, maxAge int) string {
	return (&http.Cookie{ //nolint:gosec // G124: Secure comes from config.CookieSecure, false only for local http
		Name: refreshCookie, Value: value, Path: basePath + "/auth", MaxAge: maxAge,
		HttpOnly: true, Secure: s.deps.CookieSecure, SameSite: http.SameSiteStrictMode,
	}).String()
}

// refreshToken reads the cookie for web and the body for Android.
func refreshToken(ctx context.Context, c auth.Client, body *RefreshRequest) string {
	if c == auth.ClientWeb {
		v, _ := ctx.(*gin.Context).Cookie(refreshCookie)
		return v
	}
	if body == nil || body.RefreshToken == nil {
		return ""
	}
	return *body.RefreshToken
}

func (s *server) PostAuthRegister(ctx context.Context, req PostAuthRegisterRequestObject) (PostAuthRegisterResponseObject, error) {
	c, err := client(req.Params.XClient)
	if err != nil {
		return nil, err
	}
	sess, err := s.deps.Auth.Register(ctx, auth.RegisterInput{
		Email: req.Body.Email, Password: req.Body.Password, DisplayName: req.Body.DisplayName, DemoToken: deref(req.Body.DemoToken),
		Client: c, UserAgent: userAgent(ctx),
	})
	if err != nil {
		return nil, err
	}
	return PostAuthRegister201JSONResponse{s.sessionResponse(c, sess)}, nil
}

func (s *server) PostAuthLogin(ctx context.Context, req PostAuthLoginRequestObject) (PostAuthLoginResponseObject, error) {
	c, err := client(req.Params.XClient)
	if err != nil {
		return nil, err
	}
	sess, err := s.deps.Auth.Login(ctx, auth.LoginInput{
		Email: req.Body.Email, Password: req.Body.Password, Client: c, UserAgent: userAgent(ctx), DemoToken: deref(req.Body.DemoToken),
	})
	if err != nil {
		return nil, err
	}
	return PostAuthLogin200JSONResponse{s.sessionResponse(c, sess)}, nil
}

func (s *server) PostAuthRefresh(ctx context.Context, req PostAuthRefreshRequestObject) (PostAuthRefreshResponseObject, error) {
	c, err := client(req.Params.XClient)
	if err != nil {
		return nil, err
	}
	raw := refreshToken(ctx, c, req.Body)
	if raw == "" {
		return nil, auth.ErrUnauthenticated
	}
	sess, err := s.deps.Auth.Refresh(ctx, raw, c, userAgent(ctx))
	if err != nil {
		return nil, err
	}
	return PostAuthRefresh200JSONResponse{s.sessionResponse(c, sess)}, nil
}

func (s *server) PostAuthLogout(ctx context.Context, req PostAuthLogoutRequestObject) (PostAuthLogoutResponseObject, error) {
	c, err := client(req.Params.XClient)
	if err != nil {
		return nil, err
	}
	if raw := refreshToken(ctx, c, req.Body); raw != "" {
		if err := s.deps.Auth.Logout(ctx, raw); err != nil {
			return nil, err
		}
	}
	var res PostAuthLogout204Response
	if c == auth.ClientWeb {
		cleared := s.cookie("", -1)
		res.Headers.SetCookie = &cleared
	}
	return res, nil
}

func (s *server) GetAuthMe(ctx context.Context, _ GetAuthMeRequestObject) (GetAuthMeResponseObject, error) {
	p, err := s.deps.Auth.Me(ctx, userIDFrom(ctx))
	if err != nil {
		return nil, err
	}
	return GetAuthMe200JSONResponse{Body: toMe(p)}, nil
}

func (s *server) PostAuthDemo(ctx context.Context, req PostAuthDemoRequestObject) (PostAuthDemoResponseObject, error) {
	c, err := client(req.Params.XClient)
	if err != nil {
		return nil, err
	}
	sess, err := s.deps.Demo.StartDemo(ctx, c, userAgent(ctx))
	if err != nil {
		return nil, err
	}
	return PostAuthDemo201JSONResponse{s.sessionResponse(c, sess)}, nil
}

func (s *server) PostAuthGoogle(ctx context.Context, req PostAuthGoogleRequestObject) (PostAuthGoogleResponseObject, error) {
	c, err := client(req.Params.XClient)
	if err != nil {
		return nil, err
	}
	sess, err := s.deps.Auth.GoogleSignIn(ctx, req.Body.IdToken, deref(req.Body.DemoToken), c, userAgent(ctx))
	if err != nil {
		return nil, err
	}
	return PostAuthGoogle200JSONResponse{s.sessionResponse(c, sess)}, nil
}

func (s *server) PostAuthPasswordChange(ctx context.Context, req PostAuthPasswordChangeRequestObject) (PostAuthPasswordChangeResponseObject, error) {
	current := req.Body.CurrentPassword
	if current != nil && *current == "" {
		current = nil // an empty string means "not sent", so it answers 400 REQUIRED rather than 401
	}
	if err := s.deps.Auth.SetPassword(ctx, userIDFrom(ctx), current, req.Body.NewPassword); err != nil {
		return nil, err
	}
	return PostAuthPasswordChange204Response{}, nil
}

func (s *server) PostAuthPasswordForgot(ctx context.Context, req PostAuthPasswordForgotRequestObject) (PostAuthPasswordForgotResponseObject, error) {
	if err := s.deps.Auth.RequestPasswordReset(ctx, req.Body.Email); err != nil {
		return nil, err
	}
	return PostAuthPasswordForgot202Response{}, nil
}

func (s *server) PostAuthPasswordReset(ctx context.Context, req PostAuthPasswordResetRequestObject) (PostAuthPasswordResetResponseObject, error) {
	if err := s.deps.Auth.ResetPassword(ctx, req.Body.Email, req.Body.Code, req.Body.NewPassword); err != nil {
		return nil, err
	}
	return PostAuthPasswordReset204Response{}, nil
}

func (s *server) PatchMe(ctx context.Context, req PatchMeRequestObject) (PatchMeResponseObject, error) {
	b := req.Body
	in := auth.ProfileUpdate{DisplayName: b.DisplayName, Timezone: b.Timezone}
	if b.Locale != nil {
		l := string(*b.Locale)
		in.Locale = &l
	}
	if b.IncomeFrequency != nil {
		f := string(*b.IncomeFrequency)
		in.IncomeFrequency = &f
	}
	if b.IncomeAnchor != nil {
		in.IncomeAnchor = &b.IncomeAnchor.Time
	}
	p, err := s.deps.Auth.UpdateProfile(ctx, userIDFrom(ctx), in)
	if err != nil {
		return nil, err
	}
	return PatchMe200JSONResponse{Body: toMe(p)}, nil
}

func (s *server) DeleteMe(ctx context.Context, req DeleteMeRequestObject) (DeleteMeResponseObject, error) {
	c, err := client(req.Params.XClient)
	if err != nil {
		return nil, err
	}
	in := auth.DeleteInput{Password: req.Body.Password, GoogleIDToken: req.Body.GoogleIdToken}
	if err := s.deps.Auth.DeleteAccount(ctx, userIDFrom(ctx), in); err != nil {
		return nil, err
	}
	var res DeleteMe204Response
	if c == auth.ClientWeb {
		cleared := s.cookie("", -1)
		res.Headers.SetCookie = &cleared
	}
	return res, nil
}
