#include "evaluators.hpp"
using I = int64_t;
using Wide = __int128_t;
constexpr std::array<U,10> primes{536870909,536870879,536870869,536870849,536870839,
                                  536870837,536870819,536870813,536870791,536870779};
constexpr U checkPrime=536870767;
using Key=std::array<uint8_t,8>;
const Point shift{3721011,926510,6733210,583315,2514019,935172,791390,320211};
Q code(const Key& key) {
    Q c=0;
    for(int i=0;i<8;++i)c|=Q(key[i])<<(5*i);
    return c;
}
struct Grid {
    std::vector<Key> keys;
    std::array<std::vector<int>,8> lines;
    void enumerate(int i,V b,Key key){
        if(i==8){keys.push_back(key);return;}
        while(*std::min_element(b.begin(),b.end())>=0){
            enumerate(i+1,b,key);
            for(int j=0;j<8;++j)b[j]-=weights[i][j];
            ++key[i];
        }
    }
    Grid(const Model& m,int K){
        V bound{};
        for(int i=0;i<8;++i){
            std::vector<int> values(8,0);
            for(auto root:m.roots)values.push_back(root[i]);
            std::sort(values.rbegin(),values.rend());
            bound[i]=std::accumulate(values.begin(),values.begin()+K,0);
        }
        enumerate(0,bound,{});
        require(keys.size()==(K==6?38:950077),"unexpected grid");
        std::unordered_map<Q,int> index;
        index.reserve(keys.size());
        for(size_t j=0;j<keys.size();++j)index.emplace(code(keys[j]),j);
        for(int i=0;i<8;++i){
            auto& axis=lines[i];
            for(auto key:keys)if(!key[i]){
                size_t start=axis.size();
                axis.push_back(0);
                while(key[i]<32){
                    auto it=index.find(code(key));
                    if(it==index.end())break;
                    axis.push_back(it->second);
                    ++key[i];
                }
                if(key[i]==1)axis.resize(start);
                else axis[start]=key[i];
            }
        }
    }
};
using Table=std::vector<U>;
void interpolate(const Grid& grid,Table& data,int K){
    Field f(prime);
    U inv[32]{};
    for(int i=1;i<32;++i)inv[i]=f.inv(i);
    // All axes must reach the Newton basis before any monomial conversion.
    for(int pass=0;pass<2;++pass)for(int axis=0;axis<8;++axis){
        const auto& lines=grid.lines[axis];
        std::vector<int> starts;
        for(size_t s=0;s<lines.size();s+=lines[s]+1)starts.push_back(int(s));
        #pragma omp parallel for schedule(static)
        for(int s=0;s<int(starts.size());++s){
            int n=lines[starts[s]];
            const int* ids=&lines[starts[s]+1];
            U* r[32];
            for(int j=0;j<n;++j)r[j]=data.data()+size_t(ids[j])*K;
            if(pass==0){
                for(int d=1;d<n;++d)for(int j=n-1;j>=d;--j)
                    for(int k=0;k<K;++k)r[j][k]=f.mul(f.sub(r[j][k],r[j-1][k]),inv[d]);
            }else{
                for(int d=n-2;d>=0;--d)for(int j=d;j<n-1;++j)
                    for(int k=0;k<K;++k)r[j][k]=f.sub(r[j][k],f.mul(shift[axis]+d,r[j+1][k]));
            }
        }
    }
}
template<class T> void writeArray(std::ofstream& stream,const std::vector<T>& v){
    stream.write(reinterpret_cast<const char*>(v.data()),v.size()*sizeof(T));
    require(bool(stream),"binary write failed");
}
std::vector<U> atPoint(const Grid& grid,const Table& data,int K,Point x){
    Field f(prime);
    U powers[8][32]{};
    for(int i=0;i<8;++i){
        powers[i][0]=1;
        for(int j=1;j<32;++j)powers[i][j]=f.mul(powers[i][j-1],x[i]);
    }
    std::vector<U> result(K);
    for(size_t j=0;j<grid.keys.size();++j){
        U a=1;
        for(int i=0;i<8;++i)a=f.mul(a,powers[i][grid.keys[j][i]]);
        for(int k=0;k<K;++k)result[k]=f.add(result[k],f.mul(a,data[j*K+k]));
    }
    return result;
}
void verify(const Model& model,const Grid& grid,const Table& data,int K){
    Evaluator ev(model,prime);
    Point x{918,10213,30182,1159,24711,829,173,9282};
    require(atPoint(grid,data,K,x)==ev.eval(x,K,true),"off-grid dense check failed");
    Point dim{3875,6696000,U(6899079264ULL%prime),146325270,2450240,30380,248,147250};
    auto actual=atPoint(grid,data,K,dim);
    auto bin=binomials(ev.f);
    for(int k=1;k<=K;++k)require(actual[k-1]==bin[248][k],"dimension check failed");
}
void compute(const Model& model,const Grid& grid,int K,fs::path dir){
    const Oracle oracle;
    const Evaluator independent(model,prime);
    Table data(grid.keys.size()*K);
    int fallback=0;
    double start=omp_get_wtime();
    #pragma omp parallel for schedule(dynamic,64) reduction(+:fallback)
    for(int j=0;j<int(grid.keys.size());++j){
        Point x=shift;
        for(int i=0;i<8;++i)x[i]+=grid.keys[j][i];
        std::vector<U> y;
        try {y=oracle.eval(x,2);}
        catch(const std::runtime_error&){y=independent.eval(x,K);++fallback;}
        std::copy_n(y.begin(),K,data.begin()+size_t(j)*K);
    }
    double sampled=omp_get_wtime();
    interpolate(grid,data,K);
    double transformed=omp_get_wtime();
    verify(model,grid,data,K);
    std::ofstream out(dir/"residue.tmp",std::ios::binary);
    writeArray(out,data);out.close();require(bool(out),"failed closing residue");
    fs::rename(dir/"residue.tmp",dir/"residue.bin");
    std::ofstream log(dir/"timing.csv");
    log<<prime<<","<<sampled-start<<","<<transformed-sampled<<","<<omp_get_wtime()-transformed
       <<","<<oracle.retries<<","<<fallback<<"\n";
    log.close();require(bool(log),"timing write failed");
}
// The first three primes uniquely determine any signed 64-bit candidate.
// Verify against the other seven. The certified joint modulus ensures exactness.
struct CRT {
    Q pq=Q(primes[0])*primes[1];
    Wide modulus=Wide(pq)*primes[2];
    Field b{primes[1]},c{primes[2]};
    U ib=b.inv(primes[0]%b.p),ic=c.inv(pq%c.p);
    bool lift(const std::array<Table,10>& inputs,size_t j,I& value)const{
        Q x=inputs[0][j];
        x+=Q(primes[0])*b.mul(b.sub(inputs[1][j],x%b.p),ib);
        Wide y=Wide(x)+Wide(pq)*c.mul(c.sub(inputs[2][j],x%c.p),ic);
        if(y>modulus/2)y-=modulus;
        if(y<std::numeric_limits<I>::min()||y>std::numeric_limits<I>::max())return false;
        value=I(y);
        for(int l=3;l<10;++l){
            I p=primes[l],r=value%p;
            if(U(r<0?r+p:r)!=inputs[l][j])return false;
        }
        return true;
    }
};
void merge(const Model& model,const Grid& grid,int K,fs::path dir,fs::path out){
    std::ofstream dictionary(out/"DictFile.bin",std::ios::binary);
    writeArray(dictionary,grid.keys);dictionary.close();require(bool(dictionary),"dictionary write failed");
    std::array<std::ifstream,10> files;
    std::ofstream timings(out/"timings.csv");
    timings<<"prime,sample_s,interpolate_s,check_write_s,batch_retries,fallbacks\n";
    for(int i=0;i<10;++i){
        auto folder=dir/std::to_string(i);
        auto path=folder/"residue.bin";
        require(fs::file_size(path)==grid.keys.size()*K*4,"residue size mismatch");
        files[i].open(path,std::ios::binary);
        std::ifstream row(folder/"timing.csv");timings<<row.rdbuf();
    }
    timings.close();require(bool(timings),"timing read/write failed");
    const size_t n=grid.keys.size();
    std::vector<I> solution(n*K);
    Table check(n*K);
    CRT crt;
    for(size_t start=0;start<n;start+=16384){
        size_t count=std::min(n-start,size_t(16384))*K;
        std::array<Table,10> chunk;
        for(int i=0;i<10;++i){
            chunk[i].resize(count);
            files[i].read(reinterpret_cast<char*>(chunk[i].data()),count*4);
            require(bool(files[i]),"short residue read");
        }
        int bad=0;
        #pragma omp parallel for reduction(+:bad)
        for(int j=0;j<int(count);++j){
            I v=0;
            if(!crt.lift(chunk,j,v))++bad;
            solution[size_t(j%K)*n+start+j/K]=v;
            I r=v%I(checkPrime);
            check[start*K+j]=U(r<0?r+checkPrime:r);
        }
        require(!bad,"CRT mismatch or signed 64-bit overflow");
    }
    prime=checkPrime;
    verify(model,grid,check,K);
    std::ofstream file(out/"SolFileE8.bin",std::ios::binary);
    writeArray(file,solution);file.close();require(bool(file),"output write failed");
    std::ofstream report(out/"verification.txt");
    report<<"All ten residues agree with signed 64-bit reconstruction.\n"
          <<"Dense off-grid and dimension checks passed for each prime and fresh prime "<<checkPrime<<".\n"
          <<"k nonzero minimum maximum\n";
    for(int k=0;k<K;++k){
        auto first=solution.begin()+k*n;
        auto last=first+n;
        auto bounds=std::minmax_element(first,last);
        auto count=n-std::count(first,last,0);
        report<<k+1<<" "<<count<<" "<<*bounds.first<<" "<<*bounds.second<<"\n";
        if(k==5)require(count==24,"wedge-6 support mismatch");
    }
    report.close();require(bool(report),"report write failed");
}
int main(int argc,char** argv)try{
    require(argc>=5,"usage: e8 sample K directory primeIndex | e8 merge K directory output");
    int K=std::stoi(argv[2]);require(K==6||K==120,"expected 6 or 120");
    Model model("data"); Grid grid(model,K);
    if(std::string(argv[1])=="sample"){
        int index=std::stoi(argv[4]);
        prime=primes.at(index);
        compute(model,grid,K,argv[3]);
    }else{
        require(std::string(argv[1])=="merge","unknown stage");
        merge(model,grid,K,argv[3],argv[4]);
    }
    return 0;
}catch(const std::exception& e){std::cerr<<e.what()<<"\n";return 1;}

