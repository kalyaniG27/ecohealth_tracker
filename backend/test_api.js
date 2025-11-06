const http = require('http');

const tests = [
  {
    name: 'User Registration',
    options: {
      hostname: 'localhost',
      port: 5000,
      path: '/api/auth/register',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      }
    },
    data: {
      email: 'testuser@ecohealth.com',
      password: 'test123456',
      name: 'Test User',
      age: 25,
      weight: 65.0,
      height: 170.0,
      fitness_goal: 'weight_loss'
    }
  },
  {
    name: 'User Login',
    options: {
      hostname: 'localhost',
      port: 5000,
      path: '/api/auth/login',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      }
    },
    data: {
      email: 'testuser@ecohealth.com',
      password: 'test123456'
    }
  },
  {
    name: 'Health Check',
    options: {
      hostname: 'localhost',
      port: 5000,
      path: '/api/health',
      method: 'GET',
      headers: {
        'Content-Type': 'application/json'
      }
    },
    data: {}
  }
];

function runTest(test) {
  return new Promise((resolve) => {
    console.log(`\n🔍 Testing: ${test.name}`);
    
    const req = http.request(test.options, (res) => {
      let data = '';
      res.on('data', (chunk) => data += chunk);
      res.on('end', () => {
        try {
          const parsedData = JSON.parse(data);
          if (parsedData.success || parsedData.status === 'OK') {
            console.log(`✅ ${test.name}: SUCCESS`);
            console.log('   Response:', parsedData);
          } else {
            console.log(`⚠️ ${test.name}: Got response but可能有错误`);
            console.log('   Response:', parsedData);
          }
          resolve(parsedData);
        } catch (e) {
          console.log(`❌ ${test.name}: JSON Parse Error`);
          console.log('   Raw response:', data);
          resolve({ success: false, error: 'JSON parse error', raw: data });
        }
      });
    });

    req.on('error', (error) => {
      console.log(`❌ ${test.name}: Connection Failed`);
      console.log('   Error:', error.message);
      resolve({ success: false, error: error.message });
    });

    req.setTimeout(5000, () => {
      console.log(`❌ ${test.name}: Timeout`);
      req.destroy();
      resolve({ success: false, error: 'Request timeout' });
    });

    if (test.method !== 'GET') {
      req.write(JSON.stringify(test.data));
    }
    req.end();
  });
}

async function runAllTests() {
  console.log('🚀 Starting API Tests...');
  console.log('📍 Testing server: http://localhost:5000\n');
  
  const results = [];
  
  for (const test of tests) {
    const result = await runTest(test);
    results.push({ test: test.name, result });
    await new Promise(resolve => setTimeout(resolve, 1000));
  }
  
  console.log('\n📊 TEST SUMMARY:');
  console.log('================');
  results.forEach((item, index) => {
    const status = item.result.success || item.result.status === 'OK' ? '✅ PASS' : '❌ FAIL';
    console.log(`${index + 1}. ${item.test}: ${status}`);
  });
  
  const passed = results.filter(r => r.result.success || r.result.status === 'OK').length;
  console.log(`\n🎉 ${passed}/${results.length} tests passed!`);
}

runAllTests();