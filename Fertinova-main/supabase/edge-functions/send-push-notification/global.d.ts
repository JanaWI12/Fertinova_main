declare module 'https://deno.land/std@0.168.0/http/server.ts' {
  export function serve(handler: (req: Request) => Promise<Response> | Response): void
}

declare module 'https://esm.sh/@supabase/supabase-js@2' {
  export function createClient(url: string, key: string): any
}

declare module 'https://esm.sh/jose@5.9.6' {
  export class SignJWT {
    constructor(payload: any)
    setProtectedHeader(header: any): this
    setIssuedAt(time?: number): this
    setExpirationTime(time: string | number): this
    setIssuer(issuer: string): this
    setAudience(audience: string): this
    sign(key: CryptoKey): Promise<string>
  }
}
