// Print a greeting for each user.
export function greet(name: string) {
  return "Hello " + name
}

for (const user of ["Ada", "Grace"]) {
  console.log(greet(user))
}
