
#include <random>
#ifndef MODULUS
#define MODULUS 536870909
#endif
#include <algorithm>
#include <array>
#include <chrono>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <functional>
#include <iomanip>
#include <iostream>
#include <numeric>
#include <sstream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

namespace fs = std::filesystem;
using U = uint32_t;
using Q = uint64_t;
using V = std::array<int,8>;
constexpr int N=248, D=120;
const std::array<V,8> weights{{
    {4,7,10,8,6,4,2,5},{7,14,20,16,12,8,4,10},{10,20,30,24,18,12,6,15},
    {8,16,24,20,15,10,5,12},{6,12,18,15,12,8,4,9},{4,8,12,10,8,6,3,6},
    {2,4,6,5,4,3,2,3},{5,10,15,12,9,6,3,8}}};

void require(bool ok,const std::string& message) { if(!ok) throw std::runtime_error(message); }
struct Field {
    static constexpr U p=MODULUS;
    explicit Field(U modulus){require(modulus==p,"field mismatch");}
    U red(Q x) const {
        return U(x%MODULUS);
    }
    U add(U a,U b) const { U c=a+b; return c>=p?c-p:c; }
    U sub(U a,U b) const { return a>=b?a-b:a+p-b; }
    U mul(U a,U b) const { return red(Q(a)*b); }
    U neg(U a) const { return a?p-a:0; }
    U inv(U a) const {
        if(!a) throw std::runtime_error("division by zero");
        U r=1;
        for(U k=p-2;k;k>>=1,a=mul(a,a)) if(k&1) r=mul(r,a);
        return r;
    }
};
struct Term { int col; int first; int second; int sign; };
struct Model {
    std::array<std::vector<Term>,N> row;
    std::array<std::array<int,2>,8> probe;
    std::vector<V> roots;
    explicit Model(const fs::path& dir) {
        std::ifstream s(dir/"stencil.tsv");
        int i,j,c;
        int count=0;
        while(s>>i>>j>>c) {
            int x,y; require(bool(s>>x>>y),"truncated stencil");
            require(i>=0&&i<N&&j>=0&&j<N&&x>=0&&x<=8&&y>=0&&y<=8&&c!=0&&std::abs(c)<=2,"invalid stencil");
            row.at(i).push_back({j,x,y,c}); ++count;
        }
        require(count==870,"expected 870 stencil entries");
        std::ifstream r(dir/"roots.tsv");
        V v;
        while(r>>v[0]) {
            for(int i=1;i<8;++i) require(bool(r>>v[i]),"truncated roots");
            roots.push_back(v);
        }
        require(roots.size()==240,"expected 240 roots");
        for(int i=0;i<8;++i) {
            v={}; v[i]=1;
            probe[i][0]=int(std::find(roots.begin(),roots.end(),v)-roots.begin());
            v[i]=-1;
            probe[i][1]=int(std::find(roots.begin(),roots.end(),v)-roots.begin());
            require(probe[i][0]<240&&probe[i][1]<240,"missing simple root");
        }
        for(const auto& entries:row) require(entries.size()<=32,"row exceeds accumulator bound");
    }
};
using Binom=std::array<std::array<U,249>,249>;
Binom binomials(const Field& f) {
    Binom b{};
    for(int i=0;i<=248;++i){ b[i][0]=b[i][i]=1; for(int j=1;j<i;++j)b[i][j]=f.add(b[i-1][j],b[i-1][j-1]); }
    return b;
}
std::array<U,9> parameters(const Field& f,const std::array<U,8>& x) {
    auto a=[&](U l,U r){return f.add(l,r);};
    auto s=[&](U l,U r){return f.sub(l,r);};
    auto m=[&](U l,U r){return f.mul(l,r);};
    std::array<U,9> t{}; t[8]=1;
    U& u=t[6]; u=a(x[6],1);
    U& v=t[0]; v=a(x[0],u);
    U& w=t[5]; w=a(s(x[5],1),a(u,v));
    U& y=t[7]; y=a(s(x[7],u),a(w,v));
    U vu=m(v,u), uu=m(u,u);
    t[4]=a(s(s(a(a(x[4],1),y),u),v),vu);
    t[1]=a(s(a(s(a(x[1],u),uu),t[4]),v),vu);
    t[3]=s(x[3],1);
    for(U term:{u,m(u,y),uu,t[4],v,m(v,w)}) t[3]=a(t[3],term);
    for(U term:{w,m(w,u),vu,vu}) t[3]=s(t[3],term);
    t[2]=a(x[2],1);
    for(U term:{m(uu,u),m(w,y),t[1],vu,vu,m(v,t[4])}) t[2]=a(t[2],term);
    for(U term:{y,u,uu,m(w,w),m(v,uu),m(v,v)}) t[2]=s(t[2],term);
    return t;
}
struct Evaluator {
    const Model& model;
    Field f;
    std::array<std::array<U,121>,121> finish{};
    std::array<std::array<U,121>,241> momentWeights{};
    explicit Evaluator(const Model& m,U p):model(m),f(p) {
        auto b=binomials(f);
        for(int j=0;j<=240;++j) for(int i=0;i*2<=j;++i)
            momentWeights[j][i]=(i*2==j)?b[j][i]:f.add(b[j][i],b[j][i]);
        for(int k=0;k<=120;++k) for(int j=0;j<=k;++j) {
            int d=120-j;
            U val=0;
            for(int l=0;l<=8;++l) {
                int a=k-j-l;
                if(a>=0&&a%2==0&&a/2<=d) val=f.add(val,f.mul(b[8][l],b[d][a/2]));
            }
            finish[k][j]=(d%2)?f.neg(val):val;
        }
    }
    using Values=std::array<std::array<U,32>,N>;
    Values matrix(const std::array<U,9>& t) const {
        std::array<std::array<U,9>,9> m{};
        for(int i=0;i<9;++i)for(int j=i;j<9;++j)m[i][j]=m[j][i]=f.mul(t[i],t[j]);
        Values out{};
        for(int i=0;i<N;++i)for(size_t j=0;j<model.row[i].size();++j) {
            const Term& z=model.row[i][j];
            U a=m[z.first][z.second];
            if(std::abs(z.sign)==2)a=f.add(a,a);
            out[i][j]=z.sign<0?f.neg(a):a;
        }
        return out;
    }
    std::array<U,N> times(const Values& a,const std::array<U,N>& x) const {
        std::array<U,N> y{};
        for(int i=0;i<N;++i) {
            Q s=0;
            for(size_t j=0;j<model.row[i].size();++j)s+=Q(a[i][j])*x[model.row[i][j].col];
            y[i]=f.red(s);
        }
        return y;
    }
    std::vector<U> recurrence(const Values& a,int from,int to) const {
        std::array<U,241> power{}, sym{};
        std::array<U,N> v{}; v[from]=1;
        for(int j=0;j<=240;++j) { power[j]=v[to]; if(j<240)v=times(a,v); }
        for(int j=0;j<=240;++j) {
            Q sum=0; U rem=0;
            for(int i=0;i*2<=j;++i) {
                sum+=Q(momentWeights[j][i])*power[j-2*i];
                if(i%32==31){rem=f.add(rem,f.red(sum));sum=0;}
            }
            sym[j]=f.add(rem,f.red(sum));
        }
        std::array<U,240> sequence{};
        for(int j=0;j<240;++j)sequence[j]=f.sub(sym[j+1],f.add(sym[j],sym[j]));
        std::array<U,241> c{},b{}; c[0]=b[0]=1;
        int L=0, shift=1, bdeg=0;
        U invLast=1;
        for(int j=0;j<240;++j) {
            U diff=sequence[j]; Q acc=0;
            for(int i=1;i<=L;++i) {
                acc+=Q(c[i])*sequence[j-i];
                if(i%32==0){diff=f.add(diff,f.red(acc));acc=0;}
            }
            diff=f.add(diff,f.red(acc));
            if(!diff){++shift;continue;}
            auto prev=c;
            U correction=f.mul(diff,invLast);
            for(int i=0;i<=bdeg;++i)c[i+shift]=f.sub(c[i+shift],f.mul(correction,b[i]));
            if(2*L<=j) { b=prev;bdeg=L;L=j+1-L;shift=1;invLast=f.inv(diff); }
            else ++shift;
        }
        if(L!=120)return {};
        return {c.begin(),c.begin()+121};
    }
    std::vector<U> dense(const Values& a,int kmax) const {
        std::vector<std::array<U,N>> h(N);
        for(int i=0;i<N;++i)for(size_t j=0;j<model.row[i].size();++j)h[i][model.row[i][j].col]=a[i][j];
        for(int m=1;m<N;++m) {
            int k=m; while(k<N&&!h[k][m-1])++k;
            if(k==N)continue;
            if(k!=m){std::swap(h[k],h[m]);for(auto& row:h)std::swap(row[k],row[m]);}
            U inv=f.inv(h[m][m-1]);
            for(int i=m+1;i<N;++i) if(h[i][m-1]) {
                U z=f.mul(h[i][m-1],inv);
                for(int j=m-1;j<N;++j)h[i][j]=f.sub(h[i][j],f.mul(z,h[m][j]));
                for(int j=0;j<N;++j)h[j][m]=f.add(h[j][m],f.mul(z,h[j][i]));
            }
        }
        std::vector<std::vector<U>> poly(N+1); poly[0]={1};
        for(int i=1;i<=N;++i) {
            poly[i].resize(i+1);
            for(int j=0;j<i;++j) {
                poly[i][j+1]=f.add(poly[i][j+1],poly[i-1][j]);
                poly[i][j]=f.sub(poly[i][j],f.mul(h[i-1][i-1],poly[i-1][j]));
            }
            U prod=1;
            for(int j=i-2;j>=0;--j) {
                prod=f.mul(prod,h[j+1][j]); if(!prod)break;
                U z=f.mul(prod,h[j][i-1]);
                if(z)for(int l=0;l<=j;++l)poly[i][l]=f.sub(poly[i][l],f.mul(z,poly[j][l]));
            }
        }
        std::vector<U> out(kmax);
        for(int k=1;k<=kmax;++k)out[k-1]=(k%2)?f.neg(poly[N][N-k]):poly[N][N-k];
        return out;
    }
    std::vector<U> eval(const std::array<U,8>& x,int kmax,bool forcedDense=false) const {
        auto a=matrix(parameters(f,x));
        if(forcedDense)return dense(a,kmax);
        for(int i=0;i<3;++i) {
            auto coeff=recurrence(a,model.probe[i][0],model.probe[i][1]);
            if(coeff.empty())continue;
            std::vector<U> out(kmax);
            for(int k=1;k<=kmax;++k) {
                U r=0; Q s=0;
                for(int j=0;j<=k;++j) {
                    s+=Q(finish[k][j])*coeff[j];
                    if(j%32==31){r=f.add(r,f.red(s));s=0;}
                }
                out[k-1]=f.add(r,f.red(s));
            }
            return out;
        }
        return dense(a,kmax);
    }
};

constexpr U prime=MODULUS;
static_assert(prime>146325270 && prime<(1u<<29),"use a supported prime");
struct Z {
    U x=0;
    Z()=default;
    Z(long long y):x((y%prime+prime)%prime){}
    static Z raw(U x){ Z a; a.x=x; return a; }
    friend Z operator+(Z a,Z b){U c=a.x+b.x;return raw(c>=prime?c-prime:c);}
    friend Z operator-(Z a,Z b){return raw(a.x>=b.x?a.x-b.x:a.x+prime-b.x);}
    friend Z operator*(Z a,Z b){return raw(Q(a.x)*b.x%prime);}
    Z pow(U n)const{ Z a=*this,r=1;for(;n;n>>=1,a=a*a)if(n&1)r=r*a;return r; }
    Z inv()const{if(!x)throw std::runtime_error("singular");return pow(prime-2);}
    friend Z operator/(Z a,Z b){return a*b.inv();}
};
using Point=std::array<U,8>;
// Invert Kumar-Shioda Theorem 15 after converting Brini to Bourbaki order.
struct Surface {
    Z p0,p1,p2,q0,q1,q2,q3,q4;
    Surface(Point x){
        q4=(248-Z(x[6]))/64;
        p2=(Z(x[0])+1600*q4-3875)/1536;
        q3=(Z(x[5])+15680*q4-4608*p2-30380)/4096;
        p1=(147250-Z(x[7])-91200*q4+24576*q3+81408*p2)/32768;
        q2=(110592*q4*q4-1536*(128*p2+1235)*q4+724992*q3+65536*p2*p2+1062912*p2-229376*p1+2450240-x[4])/262144;
        p0=(Z(x[1])/64-14144*q4*q4+72*(384*p2+1225)*q4-11200*q3+4096*q2-13312*p2*p2-87072*p2+17920*p1-104625)/16384;
        q1=(Z(x[3])-24760320*q4*q4+64*(106496*q3+738816*p2-163840*p1+2360085)*q4-12288*(512*p2+4797)*q3+30670848*q2-20250624*p2*p2+512*(16384*p1-235911)*p2+45154304*p1-13631488*p0-146325270)/16777216;
        Z top=(Z(0)-91750400)*q4*q4*q4+12288*(25600*p2+222101)*q4*q4
          -256*(4530176*q3-65536*q2+1392640*p2*p2+21778944*p2-8159232*p1+2621440*p0+34773585)*q4;
        q0=((top-x[2])/32+4718592*q3*q3+384*(80896*p2-32768*p1+225379)*q3-29589504*q2+30408704*q1
          +4194304*p2*p2*p2+88129536*p2*p2-64*(876544*p1-262144*p0-4399923)*p2
          +8388608*p1*p1-133996544*p1+65175552*p0+215596227)/33554432;
    }
};
struct Poly {
    Z v[12]; int d=0;
    Poly(Z a=0){v[0]=a;}
    Poly(int a):Poly(Z(a)){}
    void trim(){while(d&&!v[d].x)--d;}
    friend Poly operator+(Poly a,const Poly& b){
        for(int i=0;i<=b.d;++i)a.v[i]=a.v[i]+b.v[i];
        a.d=std::max(a.d,b.d);a.trim();return a;
    }
    friend Poly operator-(Poly a,const Poly& b){
        for(int i=0;i<=b.d;++i)a.v[i]=a.v[i]-b.v[i];
        a.d=std::max(a.d,b.d);a.trim();return a;
    }
    friend Poly operator*(const Poly& a,const Poly& b){
        Poly c;c.d=a.d+b.d;
        if(c.d>=12)throw std::runtime_error("degree");
        for(int i=0;i<=a.d;++i)for(int j=0;j<=b.d;++j)c.v[i+j]=c.v[i+j]+a.v[i]*b.v[j];
        c.trim();return c;
    }
};
Z resultant(Poly a,Poly b){
    Z r=1;
    while(b.d){
        if((a.d*b.d)&1)r=0-r;
        int old=a.d;
        Z inv=b.v[b.d].inv();
        while(a.d>=b.d){
            Z c=a.v[a.d]*inv;
            for(int j=0;j<b.d;++j)a.v[a.d-b.d+j]=a.v[a.d-b.d+j]-c*b.v[j];
            a.v[a.d]=0;a.trim();
        }
        r=r*b.v[b.d].pow(old-a.d);
        std::swap(a,b);
    }
    return r*b.v[0].pow(a.d);
}
Z determinant(Poly a,Poly b){
    Z t[18][18]{};
    int n=a.d+b.d;
    for(int i=0;i<b.d;++i)for(int j=0;j<=a.d;++j)t[i][i+j]=a.v[a.d-j];
    for(int i=0;i<a.d;++i)for(int j=0;j<=b.d;++j)t[i+b.d][i+j]=b.v[b.d-j];
    Z r=1;
    for(int i=0;i<n;++i){
        int k=i;while(k<n&&!t[k][i].x)++k;
        if(k==n)return 0;
        if(k!=i){std::swap(t[k],t[i]);r=0-r;}
        r=r*t[i][i];Z inv=t[i][i].inv();
        for(int j=i+1;j<n;++j)if(t[j][i].x){
            Z z=t[j][i]*inv;
            for(int l=i+1;l<n;++l)t[j][l]=t[j][l]-z*t[i][l];
        }
    }
    return r;
}
struct Pair {Poly a,b;};
struct Input {Pair main, extra;};
struct Node {
    Z w,g,h2,inv2h2,r2inv,scale;
    Node(Z w):w(w),g(Z(4)/(w-2)),h2(g*g*(g+1)),inv2h2(Z(1)/(2*h2)){
        Z db=(3*g*g+2*g)*inv2h2;
        r2inv=(h2*db*db-3*g-1).inv();
    }
    Input polynomials(const Surface& s)const {
        Poly a;a.d=1;a.v[1]=1;
        Poly a2=a*a;
        // c,d,e normalized by h. Subscripts indicate powers of b.
        Poly c=(a*(3*g*g+2*g)+1)*inv2h2;
        Poly d0=(s.q4+g*s.p2+a2*(3*g+1)-c*c*h2)*inv2h2;
        Z d1=(3*g*g+2*g)*inv2h2;
        Poly e0=(s.q3+g*s.p1+a*s.p2+a*a2-c*d0*(2*h2))*inv2h2;
        Poly e1=(a*(6*g+2)-c*(2*h2*d1))*inv2h2;
        // First residual is b^2+r*b+z. Reduce other residuals modulo it.
        Poly r=(h2*(2*c*e1+d0*(2*d1))-s.p2-3*a2)*r2inv;
        Poly z=(h2*(2*c*e0+d0*d0)-s.q2-a*s.p1-g*s.p0)*r2inv;
        Poly k2=d1*e1*(2*h2)-3*a;
        Poly l=(d0*e1+d1*e0)*(2*h2)-s.p1-k2*r;
        Poly m=d0*e0*(2*h2)-s.q1-a*s.p0-k2*z;
        Poly k3=e1*e1*h2+r;
        Poly h=e0*e1*(2*h2)-s.p0+z-k3*r;
        Poly j=e0*e0*h2-s.q0-k3*z;
        // The pair of linear remainders is l*b+m, h*b+j.
        Poly t=l*j-m*h, u=m*m-r*m*l+z*l*l;
        if(t.d!=8||u.d!=9||l.d!=3||m.d!=5)throw std::runtime_error("degrees "+std::to_string(t.d)+" "+std::to_string(u.d)+" "+std::to_string(l.d)+" "+std::to_string(m.d));
        return {{u,t},{m,l}};
    }
    Z raw(const Surface& s,bool sylvester=false)const {
        auto input=polynomials(s);
        auto [u,t]=input.main;
        auto [m,l]=input.extra;
        auto res=sylvester?determinant:resultant;
        Z den=res(l,m);
        return res(t,u)/(den*den);
    }
};

using Block=std::array<Z,120>;
Block invert(const Block& x){
    Block prefix;
    Z prod=1;
    for(int i=0;i<120;++i){prefix[i]=prod;prod=prod*x[i];}
    Z r=prod.inv();
    for(int i=119;i>=0;--i){prefix[i]=prefix[i]*r;r=r*x[i];}
    return prefix;
}
using Pairs=std::array<Pair,120>;
// Normal Euclidean degree sequence. A zero pivot triggers scalar recomputation.
Block batchResult(Pairs& pairs,int m,int n){
    Block result;result.fill(1);
    for(;n>0;m=n,--n){
        Block high;
        for(int i=0;i<120;++i)high[i]=pairs[i].b.v[n];
        auto inv=invert(high);
        for(int i=0;i<120;++i){
            auto& a=pairs[i].a;auto& b=pairs[i].b;
            for(int k=m;k>=n;--k){
                Z c=a.v[k]*inv[i];
                for(int j=0;j<n;++j)a.v[k-n+j]=a.v[k-n+j]-c*b.v[j];
            }
            result[i]=result[i]*high[i].pow(m-n+1);
            if((m*n)&1)result[i]=0-result[i];
            for(int j=0;j<=n;++j)std::swap(a.v[j],b.v[j]);
        }
    }
    for(int i=0;i<120;++i)result[i]=result[i]*pairs[i].b.v[0];
    return result;
}

struct Oracle {
    mutable int retries=0;
    std::vector<Node> nodes;
    Z trans[120][120]{};
    std::array<Z,120> base{}, identityExterior{};
    Oracle(){
    
        Surface identity({3875,6696000,U(6899079264ULL%prime),146325270,2450240,30380,248,147250});
        for(int i=0;i<120;++i){
            Z w=i+11;
            Node node(w);
            base[i]=(w-2).pow(120);
            node.scale=base[i]/node.raw(identity);
            nodes.push_back(node);
        }
        Z choose=1;
        for(int k=0;k<120;++k) {
            choose=choose*(248-k)/(k+1);
            identityExterior[k]=choose;
        }
        // z^120 (1+z)^8 L_i(-z-1/z) is the i-th interpolation column.
        for(int i=0;i<120;++i){
            Z w=nodes[i].w,den=1;
            for(int j=0;j<120;++j)if(i!=j)den=den*(w-nodes[j].w);
            Z col[249]{};col[0]=den.inv();int d=0;
            auto append=[&](Z c0,Z c1,Z c2){
                for(int k=d+2;k>=0;--k)col[k]=c0*col[k]+(k?c1*col[k-1]:Z(0))+(k>=2?c2*col[k-2]:Z(0));
                d+=2;
            };
            for(int j=0;j<120;++j)if(i!=j)append(-1,0-nodes[j].w,-1);
            for(int j=0;j<4;++j)append(1,2,1);
            for(int k=0;k<120;++k)trans[k][i]=col[k];
        }
    }
    std::vector<U> eval(Point x,int mode=0)const{
        Surface s(x);Z y[120];
        if(mode==2)try{
            Pairs main,extra;
            for(int i=0;i<120;++i){
                auto p=nodes[i].polynomials(s);main[i]=p.main;extra[i]=p.extra;
            }
            auto num=batchResult(main,9,8);
            auto den=invert(batchResult(extra,5,3));
            for(int i=0;i<120;++i)y[i]=num[i]*den[i]*den[i]*nodes[i].scale-base[i];
        }catch(const std::runtime_error&){++retries;return eval(x,0);}
        else for(int i=0;i<120;++i)y[i]=nodes[i].raw(s,mode==1)*nodes[i].scale-base[i];
        std::vector<U> ans(120);
        for(int k=0;k<120;++k){
            Z v=identityExterior[k];
            for(int i=0;i<120;++i)v=v+trans[k][i]*y[i];
            ans[k]=v.x;
        }
        return ans;
    }
};
int main(int argc,char** argv)try{
    int n=argc>1?std::stoi(argv[1]):100;
    require(n>=10,"need 10 or more samples");
    Model model("data");
    Evaluator ev(model,prime);
    Oracle oracle;
    std::mt19937 gen(42);
    std::vector<Point> xs(n);
    for(auto& x:xs)for(auto& t:x)t=gen()%prime;
    xs[0]={}; xs[1]={3875,6696000,U(6899079264ULL%prime),146325270,2450240,30380,248,147250};
    for(int i=0;i<8;++i){xs[i+2]={};xs[i+2][i]=1;}
    std::vector<std::vector<U>> ref;
    auto time=[&](std::string name,auto method){
        auto start=std::chrono::steady_clock::now();
        for(int i=0;i<n;++i){
            auto value=method(xs[i]);
            if(name=="Steinberg")ref.push_back(value);
            else for(int k=0;k<120;++k)if(value[k]!=ref[i][k]){
                std::cerr<<"Mismatch "<<i<<" k="<<k+1<<" "<<value[k]<<" expected "<<ref[i][k]<<"\n";
                throw std::runtime_error("comparison failed");
            }
        }
        std::cout<<name<<" "<<std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count()/n<<" us/point\n";
    };
    // Warm up both methods. Setup is outside the timed loop.
    require(ev.eval(xs[9],120)==oracle.eval(xs[9],2),"warmup mismatch");
    time("Steinberg",[&](Point x){return ev.eval(x,120);});
    time("Batched",[&](Point x){return oracle.eval(x,2);});
    time("Euclidean",[&](Point x){return oracle.eval(x);});
    time("Sylvester",[&](Point x){return oracle.eval(x,true);});
    for(int i:{0,1,2,3,n-1,n-2,n-3,n-4})
        require(ev.eval(xs[i],120,true)==ref[i],"dense check failed");
    for(int k=0;k<120;++k)
        require(ref[1][k]==oracle.identityExterior[k].x,"dimension check failed");
    std::cout<<"Batched retries "<<oracle.retries<<"\n";
    std::cout<<n<<" x 120 matched mod "<<prime<<"\n";
}catch(std::exception& e){std::cerr<<e.what()<<"\n";return 1;}
