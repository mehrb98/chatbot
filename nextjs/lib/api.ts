const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:3000";

export interface ApiResponse<T> {
  data: T | null;
  errors: Array<{ detail: string }>;
  meta: Record<string, unknown>;
}

export class ApiError extends Error {
  constructor(
    message: string,
    public status: number,
    public errors: Array<{ detail: string }> = []
  ) {
    super(message);
  }
}

export async function apiFetch<T>(
  path: string,
  options: RequestInit = {}
): Promise<ApiResponse<T>> {
  let response: Response;
  try {
    response = await fetch(`${API_URL}${path}`, {
      ...options,
      credentials: "include",
      headers: {
        "Content-Type": "application/json",
        ...options.headers,
      },
    });
  } catch {
    throw new ApiError(
      `Cannot reach API at ${API_URL}. Is docker compose running?`,
      0
    );
  }

  let body: ApiResponse<T>;
  try {
    body = (await response.json()) as ApiResponse<T>;
  } catch {
    throw new ApiError(`Invalid response from API (${response.status})`, response.status);
  }

  if (!response.ok) {
    throw new ApiError(
      body.errors?.[0]?.detail || "Request failed",
      response.status,
      body.errors
    );
  }

  return body;
}

export { API_URL };
